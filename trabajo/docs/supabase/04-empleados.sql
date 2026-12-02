-- Base de datos de empleados sobre el esquema carsystem. Ver trabajo/docs/empleados.md.
-- Se ejecuta después de 01, 02 y 03. Fuentes: fuentes/expediente-carsystem/01-nuestra-empresa.md (áreas, perfiles,
-- testimonios), 03-operacion-comercial.md (responsables por etapa), 08-tecnologia-e-infraestructura.md
-- (herramientas TEC-01, equipos, matriz de accesos) y 10-indice-de-evidencias.md.
-- Sin datos de contacto: el expediente no trae teléfonos ni correos de empleados.

BEGIN;
SET LOCAL search_path TO carsystem;

-- =========================================================================
-- Áreas y ficha del empleado
-- =========================================================================

CREATE TABLE areas (
  area             TEXT PRIMARY KEY,
  responsabilidad  TEXT NOT NULL
);

INSERT INTO areas (area, responsabilidad) VALUES
  ('Gerencia',       'Dirección, compras de inventario, inversiones y relación con proveedores.'),
  ('Comercial',      'Atención por todos los canales, cotizaciones, descuentos, seguimiento y quejas.'),
  ('Operaciones',    'Bodega, inventario, alistamiento, entregas y garantías.'),
  ('Administración', 'Facturación electrónica, cartera, pagos y copias de seguridad.'),
  ('Mercadeo',       'Redes sociales y pauta digital (servicio externo por horas).');

ALTER TABLE empleados ADD FOREIGN KEY (area) REFERENCES areas (area);
ALTER TABLE empleados ADD COLUMN externo BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE empleados ADD COLUMN horas_semana SMALLINT CHECK (horas_semana BETWEEN 1 AND 60);  -- NULL: no consta
UPDATE empleados SET externo = true, horas_semana = 12 WHERE empleado_id = 'E09';

CREATE TABLE responsabilidades (
  empleado_id  TEXT NOT NULL REFERENCES empleados,
  orden        SMALLINT NOT NULL,
  descripcion  TEXT NOT NULL,
  PRIMARY KEY (empleado_id, orden)
);

INSERT INTO responsabilidades (empleado_id, orden, descripcion) VALUES
  ('E01', 1, 'Negociación con proveedores'),
  ('E01', 2, 'Aprobación de compras de inventario'),
  ('E01', 3, 'Relación con talleres antiguos'),
  ('E01', 4, 'Decisiones de inversión'),
  ('E02', 1, 'Consolida la hoja de cotizaciones cada viernes'),
  ('E02', 2, 'Autoriza descuentos'),
  ('E02', 3, 'Atiende clientes por correo'),
  ('E02', 4, 'Gestiona quejas'),
  ('E03', 1, 'Atención presencial'),
  ('E03', 2, 'Línea fija'),
  ('E03', 3, 'Cotizaciones verbales en mostrador'),
  ('E03', 4, 'Cierre de caja con Diana'),
  ('E04', 1, 'WhatsApp del mostrador'),
  ('E04', 2, 'Mensajes que llegan de Instagram'),
  ('E04', 3, 'Seguimiento de pedidos'),
  ('E05', 1, 'Visita talleres dos veces por semana'),
  ('E05', 2, 'Atiende pedidos de talleres'),
  ('E05', 3, 'Difusión de promociones a talleres'),
  ('E06', 1, 'Recepción de mercancía'),
  ('E06', 2, 'Conteos físicos'),
  ('E06', 3, 'Actualización de la hoja de inventario'),
  ('E06', 4, 'Garantías con proveedores'),
  ('E07', 1, 'Alistamiento de pedidos'),
  ('E07', 2, 'Rutas de 10:00 a. m. y 3:00 p. m.'),
  ('E07', 3, 'Entrega de facturas y cobro contraentrega'),
  ('E08', 1, 'Facturación electrónica'),
  ('E08', 2, 'Cartera de talleres'),
  ('E08', 3, 'Pagos a proveedores'),
  ('E08', 4, 'Copias de seguridad'),
  ('E09', 1, 'Publicaciones en Instagram y Facebook'),
  ('E09', 2, 'Pauta digital'),
  ('E09', 3, 'Respuesta inicial a mensajes directos');

-- =========================================================================
-- Herramientas, uso y accesos
-- =========================================================================

CREATE TABLE herramientas (
  herramienta_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre          TEXT NOT NULL UNIQUE,
  tipo            TEXT NOT NULL CHECK (tipo IN ('Equipo','Software','Cuenta','Registro digital','Registro en papel')),
  es_personal     BOOLEAN,          -- true: del empleado, fuera de la empresa; NULL: no consta
  riesgo          TEXT              -- lo que el expediente dice de ella (TEC-01, TEC-03, INC)
);

INSERT INTO herramientas (nombre, tipo, es_personal, riesgo) VALUES
  ('Portátil de gerencia',                   'Equipo',            false, 'Sale del local con el gerente.'),
  ('Software contable',                      'Software',          false, 'Sin conexión con las hojas; la venta se transcribe a mano.'),
  ('Perfil de Google',                       'Cuenta',            false, 'En la cuenta de Google del gerente; se revisa ocasionalmente.'),
  ('Hoja de cotizaciones',                   'Registro digital',  false, 'En la cuenta personal de la coordinadora; todos editan.'),
  ('Hoja de inventario',                     'Registro digital',  false, 'Todos editan; dos ediciones simultáneas causaron pérdida de datos (INC-02).'),
  ('Correo ventas',                          'Cuenta',            false, 'Buzón compartido entre varias personas.'),
  ('Correo contabilidad',                    'Cuenta',            false, NULL),
  ('WhatsApp Business',                      'Cuenta',            false, 'Una cuenta en un solo dispositivo, sin respaldo de chats.'),
  ('WhatsApp Web',                           'Software',          false, 'Cliente de WhatsApp Business en el PC de mostrador.'),
  ('WhatsApp personal',                      'Cuenta',            true,  'Conversaciones con clientes fuera de los equipos de la empresa.'),
  ('Instagram y Facebook',                   'Cuenta',            false, 'Dos personas con la misma contraseña, compartida por WhatsApp; sin verificación en dos pasos.'),
  ('Administrador de anuncios',              'Software',          false, NULL),
  ('Editor de diseño en línea',              'Software',          false, NULL),
  ('PC de mostrador',                        'Equipo',            false, 'Sesión compartida «ventas»; el PC 2 tiene sistema operativo sin soporte.'),
  ('PC de bodega',                           'Equipo',            false, 'Sistema operativo sin soporte; tres días fuera de servicio (INC-05).'),
  ('Celular de mostrador',                   'Equipo',            false, 'Punto único de falla: dos días sin funcionar (INC-03).'),
  ('Celular personal',                       'Equipo',            true,  'Atiende clientes desde un dispositivo de la persona.'),
  ('Teléfono fijo',                          'Equipo',            false, 'Los precios dados por teléfono casi nunca quedan anotados.'),
  ('Disco externo',                          'Equipo',            false, 'Copias manuales; ninguna entre el 14 de agosto y el 30 de septiembre.'),
  ('Moto',                                   'Equipo',            NULL,  NULL),
  ('Lista de precios propia en el celular',  'Registro digital',  true,  'Descuentos por taller que solo conoce el asesor.'),
  ('Cuaderno de salidas',                    'Registro en papel', false, 'Se pasa a la hoja al final del día, si alcanza.'),
  ('Planilla de ruta en papel',              'Registro en papel', false, NULL);

-- Uso declarado en el perfil de cada empleado ("Herramientas que usa").
CREATE TABLE empleado_herramientas (
  empleado_id     TEXT NOT NULL REFERENCES empleados,
  herramienta_id  INTEGER NOT NULL REFERENCES herramientas,
  detalle         TEXT,
  PRIMARY KEY (empleado_id, herramienta_id)
);

INSERT INTO empleado_herramientas (empleado_id, herramienta_id, detalle)
SELECT u.empleado_id, h.herramienta_id, u.detalle
FROM (VALUES
  ('E01', 'Portátil de gerencia', NULL), ('E01', 'Software contable', 'Consulta'), ('E01', 'Perfil de Google', NULL),
  ('E02', 'Hoja de cotizaciones', NULL), ('E02', 'Correo ventas', NULL), ('E02', 'WhatsApp personal', NULL),
  ('E03', 'PC de mostrador', NULL), ('E03', 'Teléfono fijo', NULL), ('E03', 'Hoja de inventario', NULL),
  ('E04', 'Celular de mostrador', NULL), ('E04', 'WhatsApp Web', NULL), ('E04', 'Celular personal', NULL), ('E04', 'Hoja de cotizaciones', NULL),
  ('E05', 'WhatsApp personal', NULL), ('E05', 'Lista de precios propia en el celular', NULL), ('E05', 'Correo ventas', NULL),
  ('E06', 'PC de bodega', NULL), ('E06', 'Hoja de inventario', NULL), ('E06', 'Cuaderno de salidas', NULL),
  ('E07', 'Moto', NULL), ('E07', 'Celular personal', NULL), ('E07', 'Planilla de ruta en papel', NULL),
  ('E08', 'Software contable', NULL), ('E08', 'Correo contabilidad', NULL), ('E08', 'Disco externo', NULL),
  ('E09', 'Instagram y Facebook', NULL), ('E09', 'Administrador de anuncios', NULL), ('E09', 'Editor de diseño en línea', NULL)
) AS u (empleado_id, herramienta, detalle)
JOIN herramientas h ON h.nombre = u.herramienta;

-- Matriz de accesos del módulo de tecnología ("según la práctica actual, no según una política escrita").
-- Una fila por empleado y sistema con algún acceso; sin fila = sin acceso.
CREATE TABLE accesos (
  empleado_id     TEXT NOT NULL REFERENCES empleados,
  herramienta_id  INTEGER NOT NULL REFERENCES herramientas,
  nivel           TEXT NOT NULL CHECK (nivel IN ('Propietaria','Administradora','Edición','Consulta','Compartido','Ocasional')),
  compartido      BOOLEAN GENERATED ALWAYS AS (nivel IN ('Compartido','Ocasional')) STORED,
  PRIMARY KEY (empleado_id, herramienta_id)
);

INSERT INTO accesos (empleado_id, herramienta_id, nivel)
SELECT a.empleado_id, h.herramienta_id, a.nivel
FROM (VALUES
  ('E01', 'Hoja de cotizaciones', 'Edición'), ('E01', 'Hoja de inventario', 'Edición'), ('E01', 'Software contable', 'Consulta'),
  ('E02', 'Hoja de cotizaciones', 'Propietaria'), ('E02', 'Hoja de inventario', 'Propietaria'),
  ('E02', 'Correo ventas', 'Compartido'), ('E02', 'WhatsApp Business', 'Ocasional'),
  ('E03', 'Hoja de cotizaciones', 'Edición'), ('E03', 'Hoja de inventario', 'Edición'), ('E03', 'Correo ventas', 'Compartido'), ('E03', 'WhatsApp Business', 'Compartido'),
  ('E04', 'Hoja de cotizaciones', 'Edición'), ('E04', 'Hoja de inventario', 'Edición'), ('E04', 'Correo ventas', 'Compartido'), ('E04', 'WhatsApp Business', 'Compartido'),
  ('E05', 'Hoja de cotizaciones', 'Edición'), ('E05', 'Hoja de inventario', 'Edición'), ('E05', 'Correo ventas', 'Compartido'), ('E05', 'WhatsApp Business', 'Compartido'),
  ('E06', 'Hoja de inventario', 'Edición'),
  ('E07', 'Hoja de inventario', 'Edición'),
  ('E08', 'Hoja de cotizaciones', 'Consulta'), ('E08', 'Hoja de inventario', 'Consulta'), ('E08', 'Software contable', 'Administradora'),
  ('E09', 'Instagram y Facebook', 'Compartido')
) AS a (empleado_id, herramienta, nivel)
JOIN herramientas h ON h.nombre = a.herramienta;

-- =========================================================================
-- Proceso comercial (OPE-01): quién participa en cada etapa
-- =========================================================================

CREATE TABLE etapas_proceso (
  etapa              SMALLINT PRIMARY KEY CHECK (etapa BETWEEN 1 AND 9),
  nombre             TEXT NOT NULL,
  participa_cliente  BOOLEAN NOT NULL
);

INSERT INTO etapas_proceso (etapa, nombre, participa_cliente) VALUES
  (1, 'El cliente identifica la necesidad', true),
  (2, 'Contacta a Carsystem', true),
  (3, 'Un asesor recibe la solicitud', false),
  (4, 'Se identifica el vehículo y la referencia', false),
  (5, 'Se consulta el inventario', false),
  (6, 'Se prepara la cotización', false),
  (7, 'Se confirma o se pierde la venta', true),
  (8, 'Se prepara y entrega el pedido', false),
  (9, 'Se realiza seguimiento al cliente', false);

-- "Asesores" en el expediente son E03, E04 y E05; via_grupo marca las filas que vienen de esa palabra.
CREATE TABLE etapa_responsables (
  etapa        SMALLINT NOT NULL REFERENCES etapas_proceso,
  empleado_id  TEXT NOT NULL REFERENCES empleados,
  via_grupo    BOOLEAN NOT NULL DEFAULT false,
  PRIMARY KEY (etapa, empleado_id)
);

INSERT INTO etapa_responsables (etapa, empleado_id, via_grupo)
SELECT e.etapa, a.empleado_id, true
FROM (VALUES (2), (4), (5), (6), (7), (9)) AS e (etapa)
CROSS JOIN (VALUES ('E03'), ('E04'), ('E05')) AS a (empleado_id)
UNION ALL
SELECT * FROM (VALUES
  (3, 'E03', false), (3, 'E04', false), (3, 'E05', false), (3, 'E02', false),
  (4, 'E06', false),
  (5, 'E06', false), (5, 'E07', false),
  (6, 'E02', false),
  (7, 'E08', false),
  (8, 'E06', false), (8, 'E07', false), (8, 'E08', false),
  (9, 'E02', false), (9, 'E06', false)
) AS n (etapa, empleado_id, via_grupo);

-- =========================================================================
-- Testimonios (TES-01 a TES-09): referencia y tema, sin copiar el texto
-- =========================================================================

CREATE TABLE testimonios (
  testimonio_id            TEXT PRIMARY KEY CHECK (testimonio_id ~ '^TES-[0-9]{2}$'),
  empleado_id              TEXT NOT NULL UNIQUE REFERENCES empleados,
  fecha                    DATE NOT NULL,
  tema                     TEXT NOT NULL,
  evidencias_relacionadas  TEXT[] NOT NULL DEFAULT '{}'
);

INSERT INTO testimonios (testimonio_id, empleado_id, fecha, tema, evidencias_relacionadas) VALUES
  ('TES-01', 'E01', '2026-10-20', 'Sabe cuánto vende, pero no cuánto deja de vender ni por qué.', '{COT-01,VTA-01}'),
  ('TES-02', 'E02', '2026-10-20', 'Completa la hoja los viernes, incluidos motivos de pérdida que no presenció.', '{COT-01}'),
  ('TES-03', 'E03', '2026-10-21', 'Prioriza al cliente presente; los precios dados por teléfono casi nunca se anotan.', '{INT-01}'),
  ('TES-04', 'E04', '2026-10-21', 'Anota el saludo como tiempo de respuesta; el precio espera a que bodega confirme.', '{AT-01,AT-04,AT-06}'),
  ('TES-05', 'E05', '2026-10-22', 'Los talleres le escriben a su número y tiene su propia lista de precios con descuentos.', '{AT-05,AT-07,AT-08,DOC-COM-04}'),
  ('TES-06', 'E06', '2026-10-22', 'Las salidas pasan a la hoja al final del día; el conteo del 30 de septiembre no cuadró.', '{INV-01,PQR-04,INC-02}'),
  ('TES-07', 'E07', '2026-10-23', 'Lo confirmado después de las 10:00 sale en la ruta de la tarde, aunque se haya prometido otra cosa.', '{AT-08,PQR-06}'),
  ('TES-08', 'E08', '2026-10-23', 'Factura y hoja de ventas son dos registros de lo mismo; las copias se hacen cuando se acuerda.', '{VTA-01,INC-02}'),
  ('TES-09', 'E09', '2026-10-24', 'Pasa los mensajes de Instagram a Valentina y no sabe cuáles terminan en venta.', '{AT-02,MKT-01,MKT-02,DOC-COM-05}');

-- =========================================================================
-- Contradicciones entre fuentes del expediente (se marcan, no se corrigen)
-- =========================================================================

INSERT INTO calidad_datos (regla, tabla, registro_id, detalle) VALUES
  ('D-14', 'accesos', 'E05',
   'La matriz de accesos da WhatsApp Business «compartido» a los tres asesores, pero TEC-01 dice que lo usan Valentina y Andrés; Jhon Fredy atiende por su WhatsApp personal.'),
  ('D-15', 'accesos', 'E04',
   'La matriz de accesos dice que los asesores no tienen acceso a redes sociales, pero TEC-01 y el perfil de Valentina dicen que ella atiende los mensajes de Instagram con la cuenta compartida.'),
  ('D-16', 'herramientas', 'Correo ventas',
   'TEC-01 dice que el buzón de ventas lo comparten tres personas; la matriz de accesos se lo da a cuatro (coordinadora y tres asesores).');

-- =========================================================================
-- Vistas
-- =========================================================================

CREATE VIEW v_empleados WITH (security_invoker = true) AS
SELECT e.empleado_id, e.nombre, e.cargo, e.area, e.desde,
       2026 - e.desde AS anios_en_la_empresa,
       e.reporta_a, j.nombre AS jefe,
       e.externo, e.horas_semana,
       (SELECT COUNT(*) FROM responsabilidades r WHERE r.empleado_id = e.empleado_id)::INTEGER AS responsabilidades,
       (SELECT COUNT(*) FROM empleado_herramientas eh WHERE eh.empleado_id = e.empleado_id)::INTEGER AS herramientas,
       (SELECT COUNT(*) FROM empleado_herramientas eh JOIN herramientas h USING (herramienta_id)
         WHERE eh.empleado_id = e.empleado_id AND h.es_personal)::INTEGER AS herramientas_personales,
       (SELECT COUNT(*) FROM accesos a WHERE a.empleado_id = e.empleado_id AND a.compartido)::INTEGER AS accesos_compartidos,
       (SELECT COUNT(*) FROM etapa_responsables er WHERE er.empleado_id = e.empleado_id)::INTEGER AS etapas_del_proceso,
       (SELECT COUNT(*) FROM empleados s WHERE s.reporta_a = e.empleado_id)::INTEGER AS personas_a_cargo
FROM empleados e
LEFT JOIN empleados j ON j.empleado_id = e.reporta_a;

-- Actividad de jul–sep 2026 por persona (solo gerencia debe verla: es desempeño individual).
CREATE VIEW v_actividad_empleados WITH (security_invoker = true) AS
WITH inter AS (
  SELECT asesor_id AS empleado_id,
         COUNT(*) FILTER (WHERE origen_contacto <> 'Contacto saliente') AS contactos_entrantes,
         COUNT(*) FILTER (WHERE origen_contacto = 'Contacto saliente') AS seguimientos,
         COUNT(*) FILTER (WHERE motivo = 'Solicitud de cotización') AS solicitudes_cotizacion,
         COUNT(*) FILTER (WHERE fuera_de_horario AND origen_contacto <> 'Contacto saliente') AS entrantes_fuera_de_horario
  FROM v_hist_interacciones
  WHERE asesor_id IS NOT NULL
  GROUP BY asesor_id
),
cot AS (
  SELECT i.asesor_id AS empleado_id,
         COUNT(*) FILTER (WHERE q.estado = 'Ganada') AS cotizaciones_ganadas,
         percentile_cont(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM q.price_sent_at - q.first_message_at) / 3600) AS mediana_horas_hasta_precio
  FROM hist_interacciones i
  JOIN hist_cotizaciones q ON q.cotizacion_id = i.cotizacion_id
  WHERE i.motivo = 'Solicitud de cotización' AND i.asesor_id IS NOT NULL
  GROUP BY i.asesor_id
),
pqr AS (
  SELECT responsable AS empleado_id, COUNT(*) AS pqr_responsable, COUNT(*) FILTER (WHERE estado = 'Abierta') AS pqr_abiertas
  FROM hist_pqr WHERE responsable IS NOT NULL GROUP BY responsable
)
SELECT e.empleado_id, e.nombre, e.cargo,
       COALESCE(inter.contactos_entrantes, 0)::INTEGER AS contactos_entrantes,
       COALESCE(inter.seguimientos, 0)::INTEGER AS seguimientos,
       COALESCE(inter.solicitudes_cotizacion, 0)::INTEGER AS solicitudes_cotizacion,
       COALESCE(cot.cotizaciones_ganadas, 0)::INTEGER AS cotizaciones_ganadas,
       ROUND(100.0 * cot.cotizaciones_ganadas / NULLIF(inter.solicitudes_cotizacion, 0), 1) AS tasa_cierre_pct,
       ROUND(cot.mediana_horas_hasta_precio::NUMERIC, 2) AS mediana_horas_hasta_precio,
       COALESCE(inter.entrantes_fuera_de_horario, 0)::INTEGER AS entrantes_fuera_de_horario,
       COALESCE(pqr.pqr_responsable, 0)::INTEGER AS pqr_responsable,
       COALESCE(pqr.pqr_abiertas, 0)::INTEGER AS pqr_abiertas
FROM empleados e
LEFT JOIN inter ON inter.empleado_id = e.empleado_id
LEFT JOIN cot ON cot.empleado_id = e.empleado_id
LEFT JOIN pqr ON pqr.empleado_id = e.empleado_id;

-- Matriz de accesos en una fila por empleado, como la tabla del expediente.
CREATE VIEW v_matriz_accesos WITH (security_invoker = true) AS
SELECT e.empleado_id, e.nombre, e.cargo,
       COALESCE(MAX(a.nivel) FILTER (WHERE h.nombre = 'Hoja de cotizaciones'), 'Sin acceso') AS hoja_cotizaciones,
       COALESCE(MAX(a.nivel) FILTER (WHERE h.nombre = 'Hoja de inventario'), 'Sin acceso') AS hoja_inventario,
       COALESCE(MAX(a.nivel) FILTER (WHERE h.nombre = 'Software contable'), 'Sin acceso') AS software_contable,
       COALESCE(MAX(a.nivel) FILTER (WHERE h.nombre = 'Correo ventas'), 'Sin acceso') AS correo_ventas,
       COALESCE(MAX(a.nivel) FILTER (WHERE h.nombre = 'Instagram y Facebook'), 'Sin acceso') AS redes_sociales,
       COALESCE(MAX(a.nivel) FILTER (WHERE h.nombre = 'WhatsApp Business'), 'Sin acceso') AS whatsapp_business
FROM empleados e
LEFT JOIN accesos a ON a.empleado_id = e.empleado_id
LEFT JOIN herramientas h ON h.herramienta_id = a.herramienta_id
GROUP BY e.empleado_id, e.nombre, e.cargo;

-- =========================================================================
-- Permisos: RLS en las tablas nuevas y solo lectura para la API
-- =========================================================================

DO $$
DECLARE t TEXT;
BEGIN
  FOR t IN SELECT c.relname FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
           WHERE n.nspname = 'carsystem' AND c.relkind = 'r' AND NOT c.relrowsecurity LOOP
    EXECUTE format('ALTER TABLE carsystem.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('CREATE POLICY api ON carsystem.%I TO carsystem_api USING (true) WITH CHECK (true)', t);
  END LOOP;
END $$;

GRANT SELECT ON areas, responsabilidades, herramientas, empleado_herramientas, accesos,
  etapas_proceso, etapa_responsables, testimonios, v_empleados, v_actividad_empleados, v_matriz_accesos
TO carsystem_api;

UPDATE meta SET valor = '2' WHERE clave = 'version_esquema';

-- =========================================================================
-- Comprobación: si algún conteo no coincide, se deshace todo
-- =========================================================================

DO $$
DECLARE
  esperado CONSTANT JSONB := '{"areas":5,"responsabilidades":32,"herramientas":23,"empleado_herramientas":28,
    "accesos":25,"etapas_proceso":9,"etapa_responsables":32,"testimonios":9,"calidad_datos":46}';
  tabla TEXT;
  filas BIGINT;
BEGIN
  FOR tabla IN SELECT jsonb_object_keys(esperado) LOOP
    EXECUTE format('SELECT COUNT(*) FROM carsystem.%I', tabla) INTO filas;
    IF filas <> (esperado ->> tabla)::BIGINT THEN
      RAISE EXCEPTION 'empleados: % tiene % filas y se esperaban %', tabla, filas, esperado ->> tabla;
    END IF;
  END LOOP;
END $$;

COMMIT;
