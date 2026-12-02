-- Modelo en estrella para Power BI sobre el esquema carsystem. Ver trabajo/docs/modelo-estrella.md.
-- Se ejecuta después de 01-esquema.sql y 02-carga.sql.
-- Son vistas: no copian datos, unen histórico y MVP, y cambian en cuanto la API registra algo (hito H4).
-- Sin datos personales (SEC-05, DD-11): ni nombres de clientes ni de empleados.

BEGIN;

CREATE SCHEMA analitica;

-- =========================================================================
-- Dimensiones
-- =========================================================================

CREATE VIEW analitica.dim_fecha WITH (security_invoker = true) AS
SELECT d::DATE AS fecha,
       EXTRACT(YEAR FROM d)::INTEGER AS anio,
       EXTRACT(MONTH FROM d)::INTEGER AS mes,
       (ARRAY['Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'])[EXTRACT(MONTH FROM d)::INTEGER] AS nombre_mes,
       to_char(d, 'IYYY-"S"IW') AS semana_iso,
       EXTRACT(ISODOW FROM d)::INTEGER AS dia_semana,
       (ARRAY['Lunes','Martes','Miércoles','Jueves','Viernes','Sábado','Domingo'])[EXTRACT(ISODOW FROM d)::INTEGER] AS nombre_dia,
       f.fecha IS NOT NULL AS es_festivo,
       EXTRACT(ISODOW FROM d) < 7 AND f.fecha IS NULL AS dia_de_atencion,
       CASE WHEN d < '2026-10-01' THEN 'Expediente jul–sep 2026' ELSE 'Después del expediente' END AS etapa
FROM generate_series('2026-07-01'::DATE, '2027-12-31'::DATE, INTERVAL '1 day') AS d
LEFT JOIN carsystem.festivos f ON f.fecha = d::DATE;

CREATE VIEW analitica.dim_cliente WITH (security_invoker = true) AS
SELECT cliente_id, segmento, ciudad, zona, condicion_pago, dias_credito,
       CASE WHEN autoriza_datos THEN 'Sí' WHEN NOT autoriza_datos THEN 'No' ELSE 'No registrado' END AS autoriza_datos,
       vehiculo_marca, especialidad, primer_contacto
FROM carsystem.v_clientes
UNION ALL
SELECT 'SIN-CLIENTE', 'Sin identificar', NULL, NULL, NULL, NULL, 'No registrado', NULL, NULL, NULL;

CREATE VIEW analitica.dim_producto WITH (security_invoker = true) AS
SELECT p.sku, p.nombre, p.categoria, p.marca, pr.nombre AS proveedor, p.precio_cop,
       e.costo_promedio_cop,
       ROUND(100.0 * (p.precio_cop - e.costo_promedio_cop) / p.precio_cop, 1) AS margen_bruto_pct,
       p.garantia_meses, e.stock_minimo, e.tiempo_reposicion_dias,
       COALESCE((SELECT bool_or(c.requiere_asesor) FROM carsystem.compatibilidades c WHERE c.sku = p.sku), true) AS requiere_asesor
FROM carsystem.productos p
JOIN carsystem.proveedores pr ON pr.proveedor_id = p.proveedor_id
JOIN carsystem.existencias e ON e.sku = p.sku
UNION ALL
SELECT 'SIN-REFERENCIA', 'Sin referencia', 'Sin referencia', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL;

CREATE VIEW analitica.dim_canal WITH (security_invoker = true) AS
SELECT * FROM (VALUES
  ('WhatsApp',  'Mensajería'),
  ('Teléfono',  'Voz'),
  ('Mostrador', 'Presencial'),
  ('Instagram', 'Redes sociales'),
  ('Facebook',  'Redes sociales'),
  ('Correo',    'Correo'),
  ('Web',       'Formulario del MVP')
) AS c (canal, tipo_canal);

CREATE VIEW analitica.dim_campana WITH (security_invoker = true) AS
SELECT campana_id, codigo_enlace, nombre, tipo, canal, fecha_inicio, fecha_fin, inversion_cop,
       inversion_cop > 0 AS es_pauta
FROM carsystem.campanas
UNION ALL
SELECT 'SIN-CAMPANA', NULL, 'Sin campaña', 'Sin campaña', NULL, NULL, NULL, 0, false;

CREATE VIEW analitica.dim_empleado WITH (security_invoker = true) AS
SELECT empleado_id, cargo, area, reporta_a
FROM carsystem.empleados
UNION ALL
SELECT 'SIN-ASESOR', 'Sin asesor registrado', 'Sin asesor', NULL;

-- =========================================================================
-- Hechos
-- =========================================================================

-- Grano: una cotización (histórico) o una solicitud (MVP). KPI-01, 02, 03, 04, 07 y 08.
CREATE VIEW analitica.fact_cotizaciones WITH (security_invoker = true) AS
SELECT q.cotizacion_id AS cotizacion_key,
       'Histórico'::TEXT AS periodo,
       q.fecha,
       q.cliente_id,
       q.canal,
       COALESCE(q.campana_id, 'SIN-CAMPANA') AS campana_id,
       COALESCE(i.asesor_id, 'SIN-ASESOR') AS empleado_id,
       COALESCE(q.origen_contacto, 'No registrado') AS origen,
       q.estado,
       q.motivo_perdida,
       1 AS referencias,
       q.cantidad AS unidades,
       p.precio_cop * q.cantidad AS valor_cotizado_cop,
       v.valor_cop AS valor_venta_cop,
       ROUND(EXTRACT(EPOCH FROM q.first_reply_at - q.first_message_at) / 3600, 2) AS horas_primera_respuesta,
       ROUND(EXTRACT(EPOCH FROM q.price_sent_at - q.first_message_at) / 3600, 2) AS horas_hasta_precio,
       q.horas_respuesta AS horas_respuesta_hoja,
       (q.price_sent_at IS NOT NULL)::INTEGER AS con_precio,
       (q.estado = 'Ganada')::INTEGER AS ganada,
       0 AS respuesta_automatica,
       (NOT carsystem.en_horario_atencion(q.first_message_at))::INTEGER AS fuera_de_horario
FROM carsystem.hist_cotizaciones q
JOIN carsystem.productos p ON p.sku = q.sku
LEFT JOIN carsystem.hist_ventas v ON v.cotizacion_id = q.cotizacion_id
LEFT JOIN carsystem.hist_interacciones i ON i.cotizacion_id = q.cotizacion_id AND i.motivo = 'Solicitud de cotización'
UNION ALL
SELECT 'S' || s.solicitud_id,
       'MVP',
       (s.first_message_at AT TIME ZONE 'America/Bogota')::DATE,
       s.cliente_id,
       s.canal,
       COALESCE(s.campana_id, 'SIN-CAMPANA'),
       COALESCE(u.empleado_id, 'SIN-ASESOR'),
       CASE WHEN s.campana_id IS NOT NULL THEN 'Enlace de campaña' ELSE 'Directo' END,
       CASE s.estado WHEN 'ganada' THEN 'Ganada' WHEN 'perdida' THEN 'Perdida' ELSE 'Abierta' END,
       c.motivo,
       COALESCE(it.referencias, 0),
       COALESCE(it.unidades, 0),
       s.valor_cotizado,
       c.valor_cop,
       ROUND(EXTRACT(EPOCH FROM s.first_reply_at - s.first_message_at) / 3600, 2),
       ROUND(EXTRACT(EPOCH FROM s.price_sent_at - s.first_message_at) / 3600, 2),
       NULL,
       (s.price_sent_at IS NOT NULL)::INTEGER,
       (s.estado = 'ganada')::INTEGER,
       s.respuesta_automatica::INTEGER,
       (NOT carsystem.en_horario_atencion(s.first_message_at))::INTEGER
FROM carsystem.solicitudes s
LEFT JOIN carsystem.usuarios u ON u.usuario_id = s.asesor_id
LEFT JOIN carsystem.cierres c ON c.solicitud_id = s.solicitud_id
LEFT JOIN (
  SELECT solicitud_id, COUNT(*)::INTEGER AS referencias, SUM(cantidad)::INTEGER AS unidades
  FROM carsystem.solicitud_items GROUP BY solicitud_id
) it ON it.solicitud_id = s.solicitud_id;

-- Grano: una referencia cotizada. Producto, margen y venta cruzada (KPI-06).
CREATE VIEW analitica.fact_lineas_cotizacion WITH (security_invoker = true) AS
SELECT q.cotizacion_id || '-1' AS linea_key,
       q.cotizacion_id AS cotizacion_key,
       'Histórico'::TEXT AS periodo,
       q.fecha,
       q.cliente_id,
       q.sku,
       q.cantidad AS unidades,
       p.precio_cop AS precio_unitario_cop,
       p.precio_cop * q.cantidad AS valor_cop,
       e.costo_promedio_cop * q.cantidad AS costo_cop,
       0 AS es_venta_cruzada,
       (q.estado = 'Ganada')::INTEGER AS ganada
FROM carsystem.hist_cotizaciones q
JOIN carsystem.productos p ON p.sku = q.sku
JOIN carsystem.existencias e ON e.sku = q.sku
UNION ALL
SELECT 'S' || i.solicitud_id || '-' || i.item_id,
       'S' || i.solicitud_id,
       'MVP',
       (s.first_message_at AT TIME ZONE 'America/Bogota')::DATE,
       s.cliente_id,
       i.sku,
       i.cantidad,
       COALESCE(i.precio_unitario, p.precio_cop),
       COALESCE(i.precio_unitario, p.precio_cop) * i.cantidad,
       e.costo_promedio_cop * i.cantidad,
       i.es_venta_cruzada::INTEGER,
       (s.estado = 'ganada')::INTEGER
FROM carsystem.solicitud_items i
JOIN carsystem.solicitudes s ON s.solicitud_id = i.solicitud_id
JOIN carsystem.productos p ON p.sku = i.sku
JOIN carsystem.existencias e ON e.sku = i.sku;

-- Grano: un contacto del histórico. Embudo, atribución y horario.
CREATE VIEW analitica.fact_interacciones WITH (security_invoker = true) AS
SELECT i.interaccion_id,
       i.fecha,
       i.hora_entrada,
       COALESCE(i.cliente_id, 'SIN-CLIENTE') AS cliente_id,
       i.canal,
       COALESCE(i.campana_id, 'SIN-CAMPANA') AS campana_id,
       COALESCE(i.asesor_id, 'SIN-ASESOR') AS empleado_id,
       COALESCE(i.sku_consultado, 'SIN-REFERENCIA') AS sku,
       i.origen_contacto AS origen,
       i.motivo,
       i.resultado_grupo,
       i.cotizacion_id AS cotizacion_key,
       i.minutos_primera_respuesta,
       i.minutos_envio_precio,
       i.fuera_de_horario::INTEGER AS fuera_de_horario,
       (i.origen_contacto <> 'Contacto saliente')::INTEGER AS entrante,
       1 AS contactos
FROM carsystem.v_hist_interacciones i;

-- Grano: un recordatorio del MVP. KPI-05 y KPI-09.
CREATE VIEW analitica.fact_recordatorios WITH (security_invoker = true) AS
SELECT r.recordatorio_id,
       'S' || r.solicitud_id AS cotizacion_key,
       (COALESCE(r.enviado_en, r.programado_para) AT TIME ZONE 'America/Bogota')::DATE AS fecha,
       s.cliente_id,
       COALESCE(s.campana_id, 'SIN-CAMPANA') AS campana_id,
       r.numero,
       r.version_ab,
       (r.enviado_en IS NOT NULL)::INTEGER AS enviado,
       r.recuperada::INTEGER AS recuperada
FROM carsystem.recordatorios r
JOIN carsystem.solicitudes s ON s.solicitud_id = r.solicitud_id;

-- Grano: un movimiento de stock. El saldo a una fecha es la suma hasta esa fecha.
CREATE VIEW analitica.fact_movimientos_stock WITH (security_invoker = true) AS
SELECT m.movimiento_id,
       COALESCE(c.fecha_conteo, (m.creado_en AT TIME ZONE 'America/Bogota')::DATE) AS fecha,
       m.sku,
       m.tipo,
       m.cantidad AS unidades,
       m.cantidad * e.costo_promedio_cop AS valor_costo_cop
FROM carsystem.movimientos_stock m
JOIN carsystem.existencias e ON e.sku = m.sku
LEFT JOIN carsystem.conteos_inventario c ON c.conteo_id = m.conteo_id;

-- Grano: una referencia en un conteo. Conciliación hoja frente a físico (D1, INV-01).
CREATE VIEW analitica.fact_conteos_inventario WITH (security_invoker = true) AS
SELECT c.conteo_id,
       c.fecha_conteo AS fecha,
       c.sku,
       c.stock_registrado,
       c.stock_fisico,
       c.diferencia,
       abs(c.diferencia) AS diferencia_absoluta,
       c.diferencia * e.costo_promedio_cop AS diferencia_valor_cop,
       (c.diferencia = 0)::INTEGER AS cuadra,
       c.fecha_conteo - c.ultima_actualizacion_hoja AS dias_hoja_sin_actualizar,
       (c.stock_registrado > e.stock_minimo AND c.stock_fisico <= e.stock_minimo)::INTEGER AS bajo_minimo_oculto
FROM carsystem.conteos_inventario c
JOIN carsystem.existencias e ON e.sku = c.sku;

-- =========================================================================
-- Permisos: la API solo lee la estrella; nadie más la ve
-- =========================================================================

GRANT USAGE ON SCHEMA analitica TO carsystem_api;
GRANT SELECT ON ALL TABLES IN SCHEMA analitica TO carsystem_api;

COMMIT;
