-- Carga del expediente jul–sep 2026 en el esquema carsystem.
-- Se corre con psql desde la raíz del repositorio, después de 01-esquema.sql:
--   psql "$SUPABASE_DB_URL" -f docs/supabase/02-carga.sql
-- \copy salta la fila de encabezado (y con ella el BOM) y lee las celdas vacías como NULL.
-- Todo va en una transacción: si algo falla, no queda nada a medias.

\set ON_ERROR_STOP on
\encoding UTF8

BEGIN;

-- =========================================================================
-- 1. Tablas de paso: columnas de texto con los mismos nombres de los CSV
-- =========================================================================

CREATE SCHEMA carga;

CREATE TABLE carga.productos (sku TEXT, producto TEXT, categoria TEXT, precio_cop TEXT, marca TEXT, referencia_fabricante TEXT, compatibilidad TEXT, especificacion TEXT, garantia_meses TEXT, proveedor TEXT);
CREATE TABLE carga.inventario (sku TEXT, producto TEXT, categoria TEXT, ubicacion TEXT, stock_registrado TEXT, stock_fisico TEXT, diferencia TEXT, stock_minimo TEXT, tiempo_reposicion_dias TEXT, costo_promedio_cop TEXT, ultima_actualizacion_hoja TEXT, fecha_conteo_fisico TEXT, unidades_vendidas_jul_sep TEXT);
CREATE TABLE carga.clientes (cliente_id TEXT, nombre TEXT, segmento TEXT, canal_preferido TEXT, ciudad TEXT, zona TEXT, fecha_registro TEXT, contacto TEXT, telefono TEXT, vehiculo_o_especialidad TEXT, condicion_pago TEXT, autoriza_tratamiento_datos TEXT);
CREATE TABLE carga.campanas (campana_id TEXT, nombre TEXT, canal TEXT, tipo TEXT, fecha_inicio TEXT, fecha_fin TEXT, objetivo_declarado TEXT, inversion_cop TEXT, publicaciones TEXT, alcance TEXT, interacciones TEXT, clics TEXT, mensajes_recibidos_plataforma TEXT, contactos_registrados TEXT, cotizaciones_con_origen TEXT, ventas_con_origen TEXT, valor_ventas_con_origen_cop TEXT, nota_medicion TEXT);
CREATE TABLE carga.publicaciones (post_id TEXT, fecha TEXT, red TEXT, formato TEXT, tema TEXT, texto TEXT, campana_id TEXT, pagada TEXT, alcance TEXT, me_gusta TEXT, comentarios TEXT, compartidos TEXT, guardados TEXT, interacciones TEXT, clics_enlace TEXT, mensajes_directos TEXT);
CREATE TABLE carga.cotizaciones (cotizacion_id TEXT, fecha TEXT, cliente_id TEXT, sku TEXT, cantidad TEXT, canal TEXT, horas_respuesta TEXT, estado TEXT, motivo_perdida TEXT);
CREATE TABLE carga.ventas (venta_id TEXT, cotizacion_id TEXT, fecha TEXT, cliente_id TEXT, sku TEXT, cantidad TEXT, valor_cop TEXT);
CREATE TABLE carga.pqr (pqr_id TEXT, fecha TEXT, cliente_id TEXT, venta_id TEXT, cotizacion_id TEXT, sku TEXT, tipo TEXT, canal TEXT, descripcion TEXT, estado TEXT, dias_resolucion TEXT, responsable TEXT);
CREATE TABLE carga.interacciones (interaccion_id TEXT, fecha TEXT, hora_entrada TEXT, canal TEXT, cliente_id TEXT, origen_contacto TEXT, campana_id TEXT, asesor_id TEXT, motivo TEXT, cotizacion_id TEXT, sku_consultado TEXT, minutos_primera_respuesta TEXT, minutos_envio_precio TEXT, resultado TEXT);

\copy carga.productos     FROM 'Carsystem_9_Bases_Datos/productos.csv'     WITH (FORMAT csv, HEADER true)
\copy carga.inventario    FROM 'Carsystem_9_Bases_Datos/inventario.csv'    WITH (FORMAT csv, HEADER true)
\copy carga.clientes      FROM 'Carsystem_9_Bases_Datos/clientes.csv'      WITH (FORMAT csv, HEADER true)
\copy carga.campanas      FROM 'Carsystem_9_Bases_Datos/campanas.csv'      WITH (FORMAT csv, HEADER true)
\copy carga.publicaciones FROM 'Carsystem_9_Bases_Datos/publicaciones.csv' WITH (FORMAT csv, HEADER true)
\copy carga.cotizaciones  FROM 'Carsystem_9_Bases_Datos/cotizaciones.csv'  WITH (FORMAT csv, HEADER true)
\copy carga.ventas        FROM 'Carsystem_9_Bases_Datos/ventas.csv'        WITH (FORMAT csv, HEADER true)
\copy carga.pqr           FROM 'Carsystem_9_Bases_Datos/pqr.csv'           WITH (FORMAT csv, HEADER true)
\copy carga.interacciones FROM 'Carsystem_9_Bases_Datos/interacciones.csv' WITH (FORMAT csv, HEADER true)

-- =========================================================================
-- 2. Transformación al esquema carsystem
-- =========================================================================

SET LOCAL search_path TO carsystem;

-- Empleados: no hay CSV; salen de fuentes/expediente-carsystem/01-nuestra-empresa.md.
INSERT INTO empleados (empleado_id, nombre, cargo, area, desde, reporta_a) VALUES
  ('E01', 'Hernán Castaño',     'Gerente general y fundador',             'Gerencia',       2009, NULL),
  ('E02', 'Patricia Londoño',   'Coordinadora comercial',                 'Comercial',      2015, 'E01'),
  ('E03', 'Andrés Muñoz',       'Asesor comercial · mostrador y teléfono', 'Comercial',      2018, 'E02'),
  ('E04', 'Valentina Ríos',     'Asesora comercial · WhatsApp y redes',   'Comercial',      2022, 'E02'),
  ('E05', 'Jhon Fredy Ospina',  'Asesor comercial · talleres',            'Comercial',      2014, 'E02'),
  ('E06', 'Óscar Betancur',     'Jefe de bodega e inventario',            'Operaciones',    2012, 'E01'),
  ('E07', 'Kevin Arango',       'Auxiliar de bodega y mensajero',         'Operaciones',    2023, 'E06'),
  ('E08', 'Diana Cardona',      'Auxiliar administrativa y contable',     'Administración', 2019, 'E01'),
  ('E09', 'Sara Mejía',         'Gestora de redes sociales (externa)',    'Mercadeo',       2025, 'E01');

INSERT INTO proveedores (nombre)
SELECT DISTINCT proveedor FROM carga.productos ORDER BY proveedor;

INSERT INTO productos (sku, nombre, categoria, precio_cop, marca, referencia_fabricante, compatibilidad_texto, especificacion, garantia_meses, proveedor_id)
SELECT c.sku, c.producto, c.categoria, c.precio_cop::INTEGER, c.marca, c.referencia_fabricante,
       c.compatibilidad, c.especificacion, c.garantia_meses::SMALLINT, p.proveedor_id
FROM carga.productos c
JOIN proveedores p ON p.nombre = c.proveedor;

-- Compatibilidades partidas a mano desde el texto de productos.csv (C5).
-- requiere_asesor = true cuando faltan años, línea o vehículo (D7).
INSERT INTO compatibilidades (sku, marca_vehiculo, linea, anio_desde, anio_hasta, motor, nota, requiere_asesor) VALUES
  ('FR-101', 'Mazda',     '3',        2014, 2019, NULL,          NULL,                                  false),
  ('FR-101', 'Mazda',     '2',        2015, 2020, NULL,          NULL,                                  false),
  ('FR-101', 'Mazda',     'CX-30',    2020, 2022, NULL,          NULL,                                  false),
  ('FR-102', 'Renault',   'Logan',    2013, 2020, NULL,          NULL,                                  false),
  ('FR-102', 'Renault',   'Sandero',  2013, 2020, NULL,          NULL,                                  false),
  ('FR-102', 'Renault',   'Duster',   2012, 2019, NULL,          '4x2',                                 false),
  ('MO-201', 'Chevrolet', 'Spark',    NULL, NULL, NULL,          'Rosca 3/4-16 UNF',                    true),
  ('MO-201', 'Chevrolet', 'Sail',     NULL, NULL, NULL,          'Rosca 3/4-16 UNF',                    true),
  ('MO-201', 'Chevrolet', 'Aveo',     NULL, NULL, NULL,          'Rosca 3/4-16 UNF',                    true),
  ('MO-201', 'Renault',   NULL,       NULL, NULL, '1.4/1.6',     'Rosca 3/4-16 UNF',                    true),
  ('MO-202', 'Chevrolet', 'Sail',     2011, 2019, '1.4',         NULL,                                  false),
  ('MO-202', 'Chevrolet', 'Aveo',     2008, 2017, '1.4/1.6',     NULL,                                  false),
  ('SU-301', 'Renault',   'Sandero',  2012, 2019, NULL,          'Delantero, aplica ambos lados',       false),
  ('SU-301', 'Renault',   'Logan',    2012, 2019, NULL,          'Delantero, aplica ambos lados',       false),
  ('SU-302', 'Chevrolet', 'Spark GT', 2011, 2021, NULL,          NULL,                                  false),
  ('SU-302', 'Chevrolet', 'Beat',     2011, 2021, NULL,          NULL,                                  false),
  ('EL-401', NULL,        NULL,       NULL, NULL, NULL,          'Varios modelos: polaridad y borne según vehículo', true),
  ('EL-402', 'Chevrolet', 'Sail',     2013, 2019, '1.4',         'Conector de 3 pines',                 false),
  ('RE-501', 'Chevrolet', 'Spark GT', 2011, 2020, NULL,          'Transmisión mecánica',                false),
  ('RE-501', 'Chevrolet', 'Beat',     2011, 2020, NULL,          'Transmisión mecánica',                false),
  ('RE-502', 'Renault',   NULL,       NULL, NULL, 'K4M 1.6 16V', NULL,                                  true),
  ('FI-601', 'Renault',   'Logan',    NULL, NULL, '1.6',         NULL,                                  true),
  ('FI-601', 'Renault',   'Sandero',  NULL, NULL, '1.6',         NULL,                                  true),
  ('FI-601', 'Renault',   'Duster',   NULL, NULL, '1.6',         NULL,                                  true),
  ('FI-602', 'Chevrolet', 'Sail',     NULL, NULL, NULL,          'Filtro en línea',                     true),
  ('FI-602', 'Chevrolet', 'Aveo',     NULL, NULL, NULL,          'Filtro en línea',                     true);

-- Inventario (D1): existencias con los datos fijos, conteo con registrado y físico,
-- y saldo inicial igual al físico.
INSERT INTO existencias (sku, ubicacion, stock_minimo, tiempo_reposicion_dias, costo_promedio_cop)
SELECT sku, ubicacion, stock_minimo::INTEGER, tiempo_reposicion_dias::SMALLINT, costo_promedio_cop::INTEGER
FROM carga.inventario;

INSERT INTO conteos_inventario (sku, fecha_conteo, stock_registrado, stock_fisico, ultima_actualizacion_hoja, nota)
SELECT sku, fecha_conteo_fisico::DATE, stock_registrado::INTEGER, stock_fisico::INTEGER,
       ultima_actualizacion_hoja::DATE, 'Conteo del expediente (INV-01)'
FROM carga.inventario;

INSERT INTO movimientos_stock (sku, tipo, cantidad, conteo_id, nota)
SELECT sku, 'saldo_inicial', stock_fisico, conteo_id, 'Saldo inicial = conteo físico (D1)'
FROM conteos_inventario;

-- B3: en particulares, «Renault Sandero 2016» → marca, línea y año; en talleres, especialidad.
INSERT INTO clientes (cliente_id, nombre, segmento, canal_preferido, ciudad, zona, fecha_registro,
                      vehiculo_marca, vehiculo_linea, vehiculo_anio, especialidad,
                      condicion_pago, dias_credito, autoriza_datos)
SELECT cliente_id, nombre, segmento, canal_preferido, NULLIF(ciudad, ''), NULLIF(zona, ''),
       NULLIF(fecha_registro, '')::DATE,
       CASE WHEN segmento = 'Particular' THEN substring(vehiculo_o_especialidad FROM '^(\S+)') END,
       CASE WHEN segmento = 'Particular' THEN substring(vehiculo_o_especialidad FROM '^\S+\s+(.+)\s+[0-9]{4}$') END,
       CASE WHEN segmento = 'Particular' THEN substring(vehiculo_o_especialidad FROM '([0-9]{4})$')::SMALLINT END,
       CASE WHEN segmento = 'Taller' THEN vehiculo_o_especialidad END,
       CASE WHEN condicion_pago LIKE 'Crédito%' THEN 'Crédito' ELSE 'Contado' END,
       COALESCE(substring(condicion_pago FROM '([0-9]+) días')::SMALLINT, 0),
       CASE autoriza_tratamiento_datos WHEN 'Sí' THEN true WHEN 'No' THEN false END
FROM carga.clientes;

INSERT INTO campanas (campana_id, nombre, canal, tipo, fecha_inicio, fecha_fin, objetivo_declarado, inversion_cop,
                      alcance, interacciones, clics, mensajes_recibidos_plataforma, nota_medicion)
SELECT campana_id, nombre, canal, tipo, fecha_inicio::DATE, fecha_fin::DATE, objetivo_declarado, inversion_cop::INTEGER,
       NULLIF(alcance, '')::INTEGER, NULLIF(interacciones, '')::INTEGER, NULLIF(clics, '')::INTEGER,
       NULLIF(mensajes_recibidos_plataforma, '')::INTEGER, nota_medicion
FROM carga.campanas;

-- Festivos de Colombia de jul a dic 2026 (dato externo; el horario dice «festivos: cerrado»).
-- Los 3 primeros caen en el periodo del expediente; los demás, en el de operación del MVP.
INSERT INTO festivos (fecha, nombre) VALUES
  ('2026-07-20', 'Día de la Independencia'),
  ('2026-08-07', 'Batalla de Boyacá'),
  ('2026-08-17', 'Asunción de la Virgen (trasladado)'),
  ('2026-10-12', 'Día de la Raza'),
  ('2026-11-02', 'Todos los Santos (trasladado)'),
  ('2026-11-16', 'Independencia de Cartagena (trasladado)'),
  ('2026-12-08', 'Inmaculada Concepción'),
  ('2026-12-25', 'Navidad');

INSERT INTO hist_publicaciones (post_id, fecha, red, formato, tema, texto, campana_id, pagada, alcance, me_gusta,
                                comentarios, compartidos, guardados, interacciones, clics_enlace, mensajes_directos)
SELECT post_id, fecha::DATE, red, formato, tema, texto, campana_id, pagada = 'Sí',
       alcance::INTEGER, me_gusta::INTEGER, comentarios::INTEGER, compartidos::INTEGER, guardados::INTEGER,
       interacciones::INTEGER, NULLIF(clics_enlace, '')::INTEGER, mensajes_directos::INTEGER
FROM carga.publicaciones;

-- Cotizaciones con campaña, origen (C-4) y horas (C4) tomados de la interacción de solicitud.
INSERT INTO hist_cotizaciones (cotizacion_id, fecha, cliente_id, sku, cantidad, canal, horas_respuesta, estado,
                               motivo_perdida, campana_id, origen_contacto,
                               first_message_at, first_reply_at, price_sent_at)
SELECT q.cotizacion_id, q.fecha::DATE, q.cliente_id, q.sku, q.cantidad::INTEGER, q.canal, q.horas_respuesta::NUMERIC,
       q.estado, NULLIF(q.motivo_perdida, ''),
       NULLIF(i.campana_id, ''), i.origen_contacto,
       e.entrada,
       e.entrada + NULLIF(i.minutos_primera_respuesta, '')::INTEGER * INTERVAL '1 minute',
       e.entrada + NULLIF(i.minutos_envio_precio, '')::INTEGER * INTERVAL '1 minute'
FROM carga.cotizaciones q
LEFT JOIN carga.interacciones i
  ON i.cotizacion_id = q.cotizacion_id AND i.motivo = 'Solicitud de cotización'
LEFT JOIN LATERAL (
  SELECT (i.fecha::DATE + i.hora_entrada::TIME) AT TIME ZONE 'America/Bogota' AS entrada
) e ON true;

INSERT INTO hist_ventas (venta_id, cotizacion_id, fecha, cliente_id, sku, cantidad, valor_cop)
SELECT venta_id, cotizacion_id, fecha::DATE, cliente_id, sku, cantidad::INTEGER, valor_cop::INTEGER
FROM carga.ventas;

INSERT INTO hist_pqr (pqr_id, fecha, cliente_id, venta_id, cotizacion_id, sku, tipo, canal, descripcion, estado,
                      dias_resolucion, responsable)
SELECT pqr_id, fecha::DATE, cliente_id, NULLIF(venta_id, ''), NULLIF(cotizacion_id, ''), NULLIF(sku, ''),
       tipo, canal, descripcion, estado, NULLIF(dias_resolucion, '')::SMALLINT, NULLIF(responsable, '')
FROM carga.pqr;

INSERT INTO hist_interacciones (interaccion_id, fecha, hora_entrada, entrada_at, canal, cliente_id, origen_contacto,
                                campana_id, asesor_id, motivo, cotizacion_id, sku_consultado,
                                minutos_primera_respuesta, minutos_envio_precio, resultado, pqr_id)
SELECT interaccion_id, fecha::DATE, hora_entrada::TIME,
       (fecha::DATE + hora_entrada::TIME) AT TIME ZONE 'America/Bogota',
       canal, NULLIF(cliente_id, ''), origen_contacto, NULLIF(campana_id, ''), NULLIF(asesor_id, ''), motivo,
       NULLIF(cotizacion_id, ''), NULLIF(sku_consultado, ''),
       NULLIF(minutos_primera_respuesta, '')::INTEGER, NULLIF(minutos_envio_precio, '')::INTEGER,
       resultado, substring(resultado FROM 'PQR-[0-9]{2}')
FROM carga.interacciones;

INSERT INTO meta (clave, valor) VALUES
  ('version_esquema', '1'),
  ('csv_cargados', to_char(now() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'));

DROP SCHEMA carga CASCADE;

-- =========================================================================
-- 3. Calidad de datos: se marca, no se corrige (limpieza-datos.md §6)
-- =========================================================================

INSERT INTO calidad_datos (regla, tabla, registro_id, detalle)
SELECT 'D-1', 'clientes', cliente_id,
       format('Primera actividad el %s, antes de la fecha de registro (%s)', primer_contacto, fecha_registro)
FROM v_clientes WHERE primer_contacto < fecha_registro
UNION ALL
SELECT 'D-2', 'clientes', cliente_id, 'Sin fecha de registro; ver primer_contacto en v_clientes'
FROM clientes WHERE fecha_registro IS NULL
UNION ALL
SELECT 'D-3', 'clientes', cliente_id, 'Sin ciudad ni zona'
FROM clientes WHERE ciudad IS NULL OR zona IS NULL
UNION ALL
SELECT 'D-4', 'hist_cotizaciones', NULL,
       format('horas_respuesta solo toma %s valores distintos: es lo que anotó el asesor, no una medida', COUNT(DISTINCT horas_respuesta))
FROM hist_cotizaciones
UNION ALL
SELECT 'D-5', 'hist_cotizaciones', cotizacion_id, format('Sin hora de envío del precio; estado %s', estado)
FROM hist_cotizaciones WHERE price_sent_at IS NULL
UNION ALL
SELECT 'D-6', 'hist_interacciones', interaccion_id, format('Sin asesor; resultado: %s', resultado)
FROM hist_interacciones WHERE asesor_id IS NULL
UNION ALL
SELECT 'D-7', 'hist_pqr', pqr_id, 'PQR abierta sin responsable'
FROM hist_pqr WHERE estado = 'Abierta' AND responsable IS NULL
UNION ALL
SELECT 'D-8', 'hist_interacciones', interaccion_id, format('Fecha %s fuera del periodo jul–sep 2026', fecha)
FROM hist_interacciones WHERE fecha NOT BETWEEN '2026-07-01' AND '2026-09-30'
UNION ALL
SELECT 'D-9', 'hist_publicaciones', post_id,
       format('Publica $%s, que no es el precio de lista de ninguna referencia', substring(texto FROM '\$([0-9.]+[0-9])'))
FROM hist_publicaciones
WHERE texto ~ '\$[0-9]'
  AND NOT EXISTS (SELECT 1 FROM productos p
                  WHERE p.precio_cop = replace(substring(texto FROM '\$([0-9.]+[0-9])'), '.', '')::INTEGER)
UNION ALL
SELECT 'D-10', 'hist_publicaciones', p.post_id, format('Mismo texto que %s', string_agg(o.post_id, ', ' ORDER BY o.post_id))
FROM hist_publicaciones p
JOIN hist_publicaciones o ON o.texto = p.texto AND o.post_id <> p.post_id
GROUP BY p.post_id
UNION ALL
SELECT 'D-11', 'campanas', campana_id, 'Métricas con otra definición, no comparables entre campañas: ' || nota_medicion
FROM campanas WHERE nota_medicion ILIKE '%alcance =%'
UNION ALL
SELECT 'D-12', 'conteos_inventario', sku,
       format('Hoja sin actualizar %s días antes del conteo; diferencia %s unidades (%s %%)',
              fecha_conteo - ultima_actualizacion_hoja, diferencia,
              round(100.0 * diferencia / NULLIF(stock_registrado, 0)))
FROM conteos_inventario WHERE fecha_conteo - ultima_actualizacion_hoja > 7
UNION ALL
SELECT 'D-13', 'clientes', cliente_id, 'canal_preferido = Google es un origen, no un canal de atención (B5)'
FROM clientes WHERE canal_preferido = 'Google';

-- =========================================================================
-- 4. Comprobación: si algún conteo no coincide, se cancela toda la carga
-- =========================================================================

DO $$
DECLARE
  esperado CONSTANT JSONB := '{"empleados":9,"proveedores":6,"productos":12,"compatibilidades":26,"existencias":12,
    "conteos_inventario":12,"movimientos_stock":12,"clientes":12,"campanas":5,"festivos":8,"hist_publicaciones":22,
    "hist_cotizaciones":96,"hist_ventas":44,"hist_pqr":10,"hist_interacciones":204,"calidad_datos":43}';
  tabla TEXT;
  filas BIGINT;
  saldo BIGINT;
BEGIN
  FOR tabla IN SELECT jsonb_object_keys(esperado) LOOP
    EXECUTE format('SELECT COUNT(*) FROM carsystem.%I', tabla) INTO filas;
    IF filas <> (esperado ->> tabla)::BIGINT THEN
      RAISE EXCEPTION 'carga: % tiene % filas y se esperaban %', tabla, filas, esperado ->> tabla;
    END IF;
  END LOOP;
  SELECT SUM(s.saldo) INTO saldo FROM carsystem.saldo_actual s;
  IF saldo <> 127 THEN
    RAISE EXCEPTION 'carga: el saldo total es % y se esperaban 127 (conteo físico)', saldo;
  END IF;
  IF EXISTS (SELECT 1 FROM carsystem.hist_interacciones WHERE resultado_grupo = 'Otro') THEN
    RAISE EXCEPTION 'carga: hay un resultado de interacción sin grupo (B4)';
  END IF;
END $$;

COMMIT;
