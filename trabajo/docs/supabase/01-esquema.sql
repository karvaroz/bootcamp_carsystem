-- Esquema Carsystem para Supabase (PostgreSQL). Ver trabajo/docs/modelo-datos.md.
-- Requisito previo: crear el rol carsystem_api (paso 2 de trabajo/docs/modelo-datos.md §5).
-- Se ejecuta una vez, completo, en una base vacía.

BEGIN;

-- Esquema propio: no está en los "exposed schemas" de la Data API de Supabase,
-- así que las llaves anon/authenticated no pueden leerlo (R2-15).
CREATE SCHEMA carsystem;
SET LOCAL search_path TO carsystem;

-- =========================================================================
-- Personas y acceso
-- =========================================================================

CREATE TABLE empleados (
  empleado_id  TEXT PRIMARY KEY CHECK (empleado_id ~ '^E[0-9]{2}$'),
  nombre       TEXT NOT NULL,
  cargo        TEXT NOT NULL,
  area         TEXT NOT NULL CHECK (area IN ('Gerencia','Comercial','Operaciones','Administración','Mercadeo')),
  desde        SMALLINT,
  reporta_a    TEXT REFERENCES empleados
);

CREATE TABLE usuarios (
  usuario_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usuario           TEXT NOT NULL UNIQUE,
  hash_contrasena   TEXT NOT NULL,
  rol               TEXT NOT NULL CHECK (rol IN ('asesor','gerencia')),
  empleado_id       TEXT REFERENCES empleados,
  activo            BOOLEAN NOT NULL DEFAULT true,
  intentos_fallidos SMALLINT NOT NULL DEFAULT 0,
  bloqueado_hasta   TIMESTAMPTZ,
  creado_en         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE sesiones (
  token_hash  TEXT PRIMARY KEY,
  usuario_id  BIGINT NOT NULL REFERENCES usuarios,
  creada_en   TIMESTAMPTZ NOT NULL DEFAULT now(),
  expira_en   TIMESTAMPTZ NOT NULL,
  CHECK (expira_en > creada_en)
);

-- Solo inserción: los triggers de abajo bloquean UPDATE, DELETE y TRUNCATE (SEC-06).
CREATE TABLE auditoria (
  auditoria_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usuario_id    BIGINT REFERENCES usuarios,
  accion        TEXT NOT NULL,
  tabla         TEXT NOT NULL,
  registro_id   TEXT,
  antes         JSONB,
  despues       JSONB,
  creado_en     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- =========================================================================
-- Catálogo e inventario
-- =========================================================================

CREATE TABLE proveedores (
  proveedor_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre        TEXT NOT NULL UNIQUE
);

CREATE TABLE productos (
  sku                   TEXT PRIMARY KEY CHECK (sku ~ '^[A-Z]{2}-[0-9]{3}$'),
  nombre                TEXT NOT NULL,
  categoria             TEXT NOT NULL CHECK (categoria IN ('Frenos','Motor','Suspensión','Eléctrico','Refrigeración','Filtros')),
  precio_cop            INTEGER NOT NULL CHECK (precio_cop > 0),
  marca                 TEXT NOT NULL,
  referencia_fabricante TEXT NOT NULL UNIQUE,
  compatibilidad_texto  TEXT NOT NULL,
  especificacion        TEXT,
  garantia_meses        SMALLINT NOT NULL CHECK (garantia_meses >= 0),
  proveedor_id          INTEGER NOT NULL REFERENCES proveedores,
  actualizado_en        TIMESTAMPTZ NOT NULL DEFAULT now(),
  actualizado_por       BIGINT REFERENCES usuarios
);

-- Normalizada a mano desde productos.compatibilidad (hallazgo C5).
CREATE TABLE compatibilidades (
  compatibilidad_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sku                TEXT NOT NULL REFERENCES productos,
  marca_vehiculo     TEXT,                  -- NULL: varios modelos (EL-401)
  linea              TEXT,                  -- NULL: cualquier línea con ese motor
  anio_desde         SMALLINT,
  anio_hasta         SMALLINT,
  motor              TEXT,
  nota               TEXT,
  requiere_asesor    BOOLEAN NOT NULL DEFAULT false,
  CHECK (anio_desde IS NULL OR anio_hasta IS NULL OR anio_desde <= anio_hasta),
  CHECK (marca_vehiculo IS NOT NULL OR requiere_asesor)
);
CREATE INDEX compatibilidades_busqueda ON compatibilidades (marca_vehiculo, linea);

CREATE TABLE existencias (
  sku                     TEXT PRIMARY KEY REFERENCES productos,
  ubicacion               TEXT NOT NULL,
  stock_minimo            INTEGER NOT NULL CHECK (stock_minimo >= 0),
  tiempo_reposicion_dias  SMALLINT NOT NULL CHECK (tiempo_reposicion_dias > 0),
  costo_promedio_cop      INTEGER NOT NULL CHECK (costo_promedio_cop > 0),
  actualizado_en          TIMESTAMPTZ NOT NULL DEFAULT now(),
  actualizado_por         BIGINT REFERENCES usuarios
);

-- D1: se guardan los dos números de cada conteo. El registrado es el teórico (la hoja),
-- el físico es el real y es el que pasa a movimientos_stock.
CREATE TABLE conteos_inventario (
  conteo_id                  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sku                        TEXT NOT NULL REFERENCES productos,
  fecha_conteo               DATE NOT NULL,
  stock_registrado           INTEGER NOT NULL CHECK (stock_registrado >= 0),
  stock_fisico               INTEGER NOT NULL CHECK (stock_fisico >= 0),
  diferencia                 INTEGER GENERATED ALWAYS AS (stock_fisico - stock_registrado) STORED,
  ultima_actualizacion_hoja  DATE,
  registrado_por             BIGINT REFERENCES usuarios,
  nota                       TEXT,
  UNIQUE (sku, fecha_conteo)
);

-- El saldo se calcula, no se edita. Salidas con cantidad negativa.
CREATE TABLE movimientos_stock (
  movimiento_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sku            TEXT NOT NULL REFERENCES productos,
  tipo           TEXT NOT NULL CHECK (tipo IN ('saldo_inicial','entrada','salida_venta','ajuste_conteo','devolucion','garantia')),
  cantidad       INTEGER NOT NULL CHECK (cantidad <> 0),
  conteo_id      INTEGER REFERENCES conteos_inventario,
  cierre_id      BIGINT,                    -- FK al final, cuando existe cierres
  usuario_id     BIGINT REFERENCES usuarios,
  nota           TEXT,
  creado_en      TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (tipo NOT IN ('saldo_inicial','ajuste_conteo') OR conteo_id IS NOT NULL),
  CHECK (tipo <> 'salida_venta' OR (cantidad < 0 AND cierre_id IS NOT NULL))
);
CREATE INDEX movimientos_stock_sku ON movimientos_stock (sku);

-- =========================================================================
-- Clientes y marketing
-- =========================================================================

-- Teléfono y persona de contacto del CSV no se cargan (C13, SEC-05).
CREATE TABLE clientes (
  cliente_id               TEXT PRIMARY KEY CHECK (cliente_id ~ '^C[0-9]{3}$'),
  nombre                   TEXT NOT NULL,
  segmento                 TEXT NOT NULL CHECK (segmento IN ('Taller','Particular')),
  canal_preferido          TEXT CHECK (canal_preferido IN ('WhatsApp','Teléfono','Mostrador','Instagram','Facebook','Correo','Google','Web')),
  ciudad                   TEXT,
  zona                     TEXT,
  fecha_registro           DATE,
  vehiculo_marca           TEXT,            -- particulares: vehículo principal (B3), no valida compras (C6)
  vehiculo_linea           TEXT,
  vehiculo_anio            SMALLINT CHECK (vehiculo_anio BETWEEN 1950 AND 2100),
  especialidad             TEXT,            -- talleres (B3)
  condicion_pago          TEXT NOT NULL CHECK (condicion_pago IN ('Contado','Crédito')),
  dias_credito             SMALLINT NOT NULL DEFAULT 0 CHECK (dias_credito >= 0),
  correo                   TEXT,
  autoriza_datos           BOOLEAN,         -- NULL: no registrado (Ley 1581, C14)
  autoriza_datos_en        TIMESTAMPTZ,
  creado_en                TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK ((condicion_pago = 'Crédito') = (dias_credito > 0))
);
CREATE INDEX clientes_correo ON clientes (lower(correo));

CREATE TABLE campanas (
  campana_id                     TEXT PRIMARY KEY,
  codigo_enlace                  TEXT UNIQUE,   -- D5: valor de ?c= en el enlace (p. ej. WA-CMP01)
  nombre                         TEXT NOT NULL,
  canal                          TEXT NOT NULL,
  tipo                           TEXT NOT NULL CHECK (tipo IN ('Pauta','Orgánico','Difusión','Perfil local')),
  fecha_inicio                   DATE NOT NULL,
  fecha_fin                      DATE NOT NULL,
  objetivo_declarado             TEXT,
  inversion_cop                  INTEGER NOT NULL DEFAULT 0 CHECK (inversion_cop >= 0),
  alcance                        INTEGER,
  interacciones                  INTEGER,
  clics                          INTEGER,
  mensajes_recibidos_plataforma  INTEGER,
  nota_medicion                  TEXT,
  CHECK (fecha_inicio <= fecha_fin)
);

-- =========================================================================
-- Horario de atención (C-5, BR-09): L–V 7:30–18:00, sáb 7:30–13:00, domingos y festivos cerrado
-- =========================================================================

-- Único dato que no viene del expediente: los festivos oficiales de Colombia.
CREATE TABLE festivos (
  fecha   DATE PRIMARY KEY,
  nombre  TEXT NOT NULL
);

CREATE FUNCTION en_horario_atencion(ts TIMESTAMPTZ) RETURNS BOOLEAN
LANGUAGE sql STABLE SET search_path = carsystem, pg_temp AS $$
  SELECT CASE
    WHEN EXISTS (SELECT 1 FROM festivos f WHERE f.fecha = (ts AT TIME ZONE 'America/Bogota')::DATE) THEN false
    WHEN EXTRACT(ISODOW FROM ts AT TIME ZONE 'America/Bogota') = 7 THEN false
    WHEN EXTRACT(ISODOW FROM ts AT TIME ZONE 'America/Bogota') = 6
      THEN (ts AT TIME ZONE 'America/Bogota')::TIME >= '07:30' AND (ts AT TIME ZONE 'America/Bogota')::TIME < '13:00'
    ELSE (ts AT TIME ZONE 'America/Bogota')::TIME >= '07:30' AND (ts AT TIME ZONE 'America/Bogota')::TIME < '18:00'
  END
$$;

-- =========================================================================
-- Operación del MVP (nombres de trabajo/bootcamp2/T-01-diseno/data-model.md)
-- =========================================================================

CREATE TABLE solicitudes (
  solicitud_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  cliente_id            TEXT NOT NULL REFERENCES clientes,
  canal                 TEXT NOT NULL CHECK (canal IN ('WhatsApp','Teléfono','Mostrador','Instagram','Facebook','Correo','Web')),
  campana_id            TEXT REFERENCES campanas,
  asesor_id             BIGINT REFERENCES usuarios,
  estado                TEXT NOT NULL DEFAULT 'nueva' CHECK (estado IN ('nueva','en_bandeja','precio_enviado','ganada','perdida')),
  mensaje_cliente       TEXT,
  vehiculo_marca        TEXT,               -- C6: el vehículo se pide en cada solicitud
  vehiculo_linea        TEXT,
  vehiculo_anio         SMALLINT CHECK (vehiculo_anio BETWEEN 1950 AND 2100),
  urgencia              TEXT CHECK (urgencia IN ('alta','media','baja')),
  borrador_ia           TEXT,
  valor_cotizado        INTEGER CHECK (valor_cotizado > 0),
  vigencia_hasta        TIMESTAMPTZ,
  first_message_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  first_reply_at        TIMESTAMPTZ,        -- D2: primera respuesta
  price_sent_at         TIMESTAMPTZ,        -- D2: envío del precio
  envio_pendiente       BOOLEAN NOT NULL DEFAULT false,
  respuesta_automatica  BOOLEAN NOT NULL DEFAULT false,            -- KPI-02: el precio lo envió el sistema sin asesor
  autoriza_datos        BOOLEAN NOT NULL CHECK (autoriza_datos),   -- Ley 1581 obligatoria (R1-06)
  autoriza_seguimiento  BOOLEAN NOT NULL DEFAULT false,            -- autorización separada (SEC-11)
  baja_seguimiento_en   TIMESTAMPTZ,
  version_ab            CHAR(1) CHECK (version_ab IN ('A','B')),
  idempotency_key       TEXT UNIQUE,
  actualizado_en        TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (first_reply_at IS NULL OR first_reply_at >= first_message_at),
  CHECK (price_sent_at IS NULL OR price_sent_at >= first_message_at),
  CHECK (estado NOT IN ('precio_enviado','ganada') OR (price_sent_at IS NOT NULL AND valor_cotizado IS NOT NULL))
);
CREATE INDEX solicitudes_bandeja ON solicitudes (estado, first_message_at);
CREATE INDEX solicitudes_campana ON solicitudes (campana_id);

CREATE TABLE solicitud_items (
  item_id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  solicitud_id      BIGINT NOT NULL REFERENCES solicitudes ON DELETE CASCADE,
  sku               TEXT NOT NULL REFERENCES productos,
  cantidad          INTEGER NOT NULL CHECK (cantidad > 0),
  precio_unitario   INTEGER CHECK (precio_unitario > 0),
  es_venta_cruzada  BOOLEAN NOT NULL DEFAULT false,
  UNIQUE (solicitud_id, sku)
);

CREATE TABLE cierres (
  cierre_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  solicitud_id  BIGINT NOT NULL UNIQUE REFERENCES solicitudes,
  resultado     TEXT NOT NULL CHECK (resultado IN ('ganada','perdida')),
  motivo        TEXT CHECK (motivo IN ('Precio','Compró a competidor','Respuesta tardía','Sin disponibilidad','Sin seguimiento')),
  valor_cop     INTEGER,
  usuario_id    BIGINT NOT NULL REFERENCES usuarios,
  creado_en     TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK ((resultado = 'perdida' AND motivo IS NOT NULL AND valor_cop IS NULL)
      OR (resultado = 'ganada'  AND motivo IS NULL     AND valor_cop > 0))
);
ALTER TABLE movimientos_stock ADD FOREIGN KEY (cierre_id) REFERENCES cierres;

CREATE TABLE recordatorios (
  recordatorio_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  solicitud_id     BIGINT NOT NULL REFERENCES solicitudes,
  numero           SMALLINT NOT NULL CHECK (numero IN (1,2)),
  version_ab       CHAR(1) NOT NULL CHECK (version_ab IN ('A','B')),
  programado_para  TIMESTAMPTZ NOT NULL,
  enviado_en       TIMESTAMPTZ,
  recuperada       BOOLEAN NOT NULL DEFAULT false,
  UNIQUE (solicitud_id, numero)
);
CREATE INDEX recordatorios_pendientes ON recordatorios (programado_para) WHERE enviado_en IS NULL;

CREATE TABLE reglas_precio (
  regla_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tipo             TEXT NOT NULL CHECK (tipo IN ('segmento','oferta','margen_minimo')),
  segmento         TEXT CHECK (segmento IN ('Taller','Particular')),
  sku              TEXT REFERENCES productos,         -- oferta limitada a una referencia (DD-03)
  porcentaje       NUMERIC(5,2) NOT NULL CHECK (porcentaje BETWEEN 0 AND 100),
  vigente_desde    TIMESTAMPTZ NOT NULL DEFAULT now(),
  vigente_hasta    TIMESTAMPTZ,
  activo           BOOLEAN NOT NULL DEFAULT true,
  actualizado_en   TIMESTAMPTZ NOT NULL DEFAULT now(),
  actualizado_por  BIGINT REFERENCES usuarios,
  CHECK (vigente_hasta IS NULL OR vigente_hasta > vigente_desde),
  CHECK (tipo <> 'segmento' OR segmento IS NOT NULL)
);

CREATE TABLE conocimiento (
  conocimiento_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pregunta         TEXT NOT NULL,
  respuesta        TEXT NOT NULL,
  version          INTEGER NOT NULL DEFAULT 1,
  activo           BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE prompts (
  prompt_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre     TEXT NOT NULL,
  version    INTEGER NOT NULL,
  texto      TEXT NOT NULL,
  activo     BOOLEAN NOT NULL DEFAULT false,
  UNIQUE (nombre, version)
);

CREATE TABLE meta (
  clave  TEXT PRIMARY KEY,
  valor  TEXT NOT NULL
);

-- =========================================================================
-- Histórico jul–sep 2026, solo lectura (D3: separado de la operación)
-- =========================================================================

CREATE TABLE hist_cotizaciones (
  cotizacion_id     TEXT PRIMARY KEY CHECK (cotizacion_id ~ '^Q[0-9]{3}$'),
  fecha             DATE NOT NULL,
  cliente_id        TEXT NOT NULL REFERENCES clientes,
  sku               TEXT NOT NULL REFERENCES productos,
  cantidad          INTEGER NOT NULL CHECK (cantidad > 0),
  canal             TEXT NOT NULL,
  horas_respuesta   NUMERIC(4,1) NOT NULL,     -- lo que anotó el asesor (C1)
  estado            TEXT NOT NULL CHECK (estado IN ('Ganada','Perdida')),
  motivo_perdida    TEXT CHECK (motivo_perdida IN ('Precio','Compró a competidor','Respuesta tardía','Sin disponibilidad','Sin seguimiento','No registrado')),
  campana_id        TEXT REFERENCES campanas,  -- heredados de la interacción de solicitud (C-4)
  origen_contacto   TEXT,
  first_message_at  TIMESTAMPTZ,               -- reconstruidas desde interacciones (C4)
  first_reply_at    TIMESTAMPTZ,
  price_sent_at     TIMESTAMPTZ,               -- NULL en 7 cotizaciones (C3)
  CHECK ((estado = 'Perdida') = (motivo_perdida IS NOT NULL))
);

CREATE TABLE hist_ventas (
  venta_id       TEXT PRIMARY KEY CHECK (venta_id ~ '^V[0-9]{3}$'),
  cotizacion_id  TEXT NOT NULL UNIQUE REFERENCES hist_cotizaciones,
  fecha          DATE NOT NULL,
  cliente_id     TEXT NOT NULL REFERENCES clientes,
  sku            TEXT NOT NULL REFERENCES productos,
  cantidad       INTEGER NOT NULL CHECK (cantidad > 0),
  valor_cop      INTEGER NOT NULL CHECK (valor_cop > 0)
);

CREATE TABLE hist_pqr (
  pqr_id           TEXT PRIMARY KEY CHECK (pqr_id ~ '^PQR-[0-9]{2}$'),
  fecha            DATE NOT NULL,
  cliente_id       TEXT NOT NULL REFERENCES clientes,
  venta_id         TEXT REFERENCES hist_ventas,
  cotizacion_id    TEXT REFERENCES hist_cotizaciones,
  sku              TEXT REFERENCES productos,
  tipo             TEXT NOT NULL CHECK (tipo IN ('Petición','Queja','Reclamo','Garantía')),
  canal            TEXT NOT NULL,
  descripcion      TEXT NOT NULL,
  estado           TEXT NOT NULL CHECK (estado IN ('Abierta','Cerrada')),
  dias_resolucion  SMALLINT,
  responsable      TEXT REFERENCES empleados,
  CHECK (estado = 'Cerrada' OR dias_resolucion IS NULL)
);

CREATE TABLE hist_interacciones (
  interaccion_id             TEXT PRIMARY KEY CHECK (interaccion_id ~ '^I[0-9]{4}$'),
  fecha                      DATE NOT NULL,
  hora_entrada               TIME NOT NULL,
  entrada_at                 TIMESTAMPTZ NOT NULL,    -- fecha + hora en America/Bogota
  canal                      TEXT NOT NULL,
  cliente_id                 TEXT REFERENCES clientes,          -- NULL: prospecto
  origen_contacto            TEXT NOT NULL,
  campana_id                 TEXT REFERENCES campanas,
  asesor_id                  TEXT REFERENCES empleados,
  motivo                     TEXT NOT NULL,
  cotizacion_id              TEXT REFERENCES hist_cotizaciones,
  sku_consultado             TEXT REFERENCES productos,
  minutos_primera_respuesta  INTEGER,
  minutos_envio_precio       INTEGER,
  resultado                  TEXT NOT NULL,
  pqr_id                     TEXT REFERENCES hist_pqr,           -- sacado del texto de resultado (C9)
  resultado_grupo            TEXT GENERATED ALWAYS AS (          -- B4: 22 textos en 8 grupos
    CASE
      WHEN resultado = 'Cotización registrada' THEN 'Cotizó'
      WHEN resultado IN ('Respondida sin cotización','Sin disponibilidad informada') THEN 'Respondió sin cotizar'
      WHEN resultado IN ('Precio informado sin registro','Precio informado verbalmente') THEN 'Dio precio sin registro'
      WHEN resultado = 'Derivada a WhatsApp' THEN 'Derivó a WhatsApp'
      WHEN resultado IN ('Informado','Informado tras llamar a bodega') THEN 'Informó estado'
      WHEN resultado IN ('Sin respuesta registrada','Llamada no contestada') THEN 'Sin respuesta'
      WHEN resultado LIKE 'Registrada como PQR-%' THEN 'PQR'
      WHEN resultado IN ('Cliente satisfecho','Sin respuesta del cliente') THEN 'Postventa'
      ELSE 'Otro'
    END) STORED
);

CREATE TABLE hist_publicaciones (
  post_id            TEXT PRIMARY KEY,
  fecha              DATE NOT NULL,
  red                TEXT NOT NULL CHECK (red IN ('Instagram','Facebook')),
  formato            TEXT NOT NULL CHECK (formato IN ('Imagen','Carrusel','Reel','Historia')),
  tema               TEXT,
  texto              TEXT,
  campana_id         TEXT NOT NULL REFERENCES campanas,
  pagada             BOOLEAN NOT NULL,
  alcance            INTEGER NOT NULL,
  me_gusta           INTEGER NOT NULL,
  comentarios        INTEGER NOT NULL,
  compartidos        INTEGER NOT NULL,
  guardados          INTEGER NOT NULL,
  interacciones      INTEGER NOT NULL,
  clics_enlace       INTEGER,
  mensajes_directos  INTEGER NOT NULL
);

-- Problemas marcados sin corregir el dato (limpieza-datos.md §6). La llena la carga.
CREATE TABLE calidad_datos (
  calidad_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  regla        TEXT NOT NULL,       -- D-1 … D-13
  tabla        TEXT NOT NULL,
  registro_id  TEXT,                -- NULL: aplica a toda la tabla
  detalle      TEXT NOT NULL,
  creado_en    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX calidad_datos_regla ON calidad_datos (regla);

-- =========================================================================
-- Reglas en la base
-- =========================================================================

-- Auditoría: la API ejecuta SET LOCAL carsystem.usuario_id = '<id>' en cada transacción.
CREATE FUNCTION fn_auditar() RETURNS trigger
LANGUAGE plpgsql SET search_path = carsystem, pg_temp AS $$
DECLARE
  fila JSONB := COALESCE(to_jsonb(NEW), to_jsonb(OLD));
BEGIN
  INSERT INTO auditoria (usuario_id, accion, tabla, registro_id, antes, despues)
  VALUES (
    NULLIF(current_setting('carsystem.usuario_id', true), '')::BIGINT,
    TG_OP, TG_TABLE_NAME, fila ->> TG_ARGV[0],
    CASE WHEN TG_OP <> 'INSERT' THEN to_jsonb(OLD) - 'hash_contrasena' END,
    CASE WHEN TG_OP <> 'DELETE' THEN to_jsonb(NEW) - 'hash_contrasena' END
  );
  RETURN COALESCE(NEW, OLD);
END $$;

CREATE TRIGGER auditar AFTER INSERT OR UPDATE OR DELETE ON productos          FOR EACH ROW EXECUTE FUNCTION fn_auditar('sku');
CREATE TRIGGER auditar AFTER INSERT OR UPDATE OR DELETE ON existencias        FOR EACH ROW EXECUTE FUNCTION fn_auditar('sku');
CREATE TRIGGER auditar AFTER INSERT OR UPDATE OR DELETE ON conteos_inventario FOR EACH ROW EXECUTE FUNCTION fn_auditar('conteo_id');
CREATE TRIGGER auditar AFTER INSERT OR UPDATE OR DELETE ON reglas_precio      FOR EACH ROW EXECUTE FUNCTION fn_auditar('regla_id');
CREATE TRIGGER auditar AFTER INSERT OR UPDATE OR DELETE ON usuarios           FOR EACH ROW EXECUTE FUNCTION fn_auditar('usuario_id');
CREATE TRIGGER auditar AFTER INSERT OR UPDATE OR DELETE ON solicitudes        FOR EACH ROW EXECUTE FUNCTION fn_auditar('solicitud_id');
CREATE TRIGGER auditar AFTER INSERT OR UPDATE OR DELETE ON cierres            FOR EACH ROW EXECUTE FUNCTION fn_auditar('cierre_id');

CREATE FUNCTION fn_auditoria_inmutable() RETURNS trigger
LANGUAGE plpgsql SET search_path = carsystem, pg_temp AS $$
BEGIN
  RAISE EXCEPTION 'auditoria es de solo inserción';
END $$;
CREATE TRIGGER inmutable_filas    BEFORE UPDATE OR DELETE ON auditoria FOR EACH ROW       EXECUTE FUNCTION fn_auditoria_inmutable();
CREATE TRIGGER inmutable_truncate BEFORE TRUNCATE         ON auditoria FOR EACH STATEMENT EXECUTE FUNCTION fn_auditoria_inmutable();

-- El saldo nunca queda negativo. El bloqueo de la fila de existencias serializa
-- dos cierres simultáneos de la misma referencia.
CREATE FUNCTION fn_saldo_no_negativo() RETURNS trigger
LANGUAGE plpgsql SET search_path = carsystem, pg_temp AS $$
DECLARE
  saldo INTEGER;
BEGIN
  PERFORM 1 FROM existencias WHERE sku = NEW.sku FOR UPDATE;
  SELECT COALESCE(SUM(cantidad), 0) + NEW.cantidad INTO saldo FROM movimientos_stock WHERE sku = NEW.sku;
  IF saldo < 0 THEN
    RAISE EXCEPTION 'saldo insuficiente para % (quedaría en %)', NEW.sku, saldo USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER saldo_no_negativo BEFORE INSERT ON movimientos_stock FOR EACH ROW EXECUTE FUNCTION fn_saldo_no_negativo();

-- =========================================================================
-- Vistas
-- =========================================================================

CREATE VIEW saldo_actual WITH (security_invoker = true) AS
SELECT p.sku, COALESCE(SUM(m.cantidad), 0)::INTEGER AS saldo
FROM productos p
LEFT JOIN movimientos_stock m ON m.sku = p.sku
GROUP BY p.sku;

-- D1: registrado (teórico) frente a físico (real) frente a saldo del sistema.
CREATE VIEW v_conciliacion_inventario WITH (security_invoker = true) AS
SELECT c.sku, p.nombre, c.fecha_conteo,
       c.stock_registrado, c.stock_fisico, c.diferencia,
       s.saldo AS saldo_sistema, e.stock_minimo,
       (c.stock_registrado > e.stock_minimo AND c.stock_fisico <= e.stock_minimo) AS bajo_minimo_oculto,
       (s.saldo <= e.stock_minimo) AS reordenar
FROM conteos_inventario c
JOIN (SELECT sku, MAX(fecha_conteo) AS fecha_conteo FROM conteos_inventario GROUP BY sku) u
  ON u.sku = c.sku AND u.fecha_conteo = c.fecha_conteo
JOIN productos p     ON p.sku = c.sku
JOIN existencias e   ON e.sku = c.sku
JOIN saldo_actual s  ON s.sku = c.sku;

-- Lo que puede ver un cliente: disponible o no, nunca el saldo ni el costo.
CREATE VIEW v_catalogo WITH (security_invoker = true) AS
SELECT p.sku, p.nombre, p.categoria, p.marca, p.precio_cop, p.especificacion, p.garantia_meses,
       (s.saldo > 0) AS disponible
FROM productos p
JOIN saldo_actual s ON s.sku = p.sku;

-- C-5: contactos fuera del horario de atención.
CREATE VIEW v_hist_interacciones WITH (security_invoker = true) AS
SELECT i.*, NOT en_horario_atencion(i.entrada_at) AS fuera_de_horario
FROM hist_interacciones i;

-- C-6: primer contacto de cada cliente, del histórico o del MVP.
CREATE VIEW v_clientes WITH (security_invoker = true) AS
SELECT c.*, a.primer_contacto
FROM clientes c
LEFT JOIN (
  SELECT cliente_id, MIN(fecha) AS primer_contacto
  FROM (
    SELECT cliente_id, fecha FROM hist_interacciones WHERE cliente_id IS NOT NULL
    UNION ALL
    SELECT cliente_id, fecha FROM hist_cotizaciones
    UNION ALL
    SELECT cliente_id, (first_message_at AT TIME ZONE 'America/Bogota')::DATE FROM solicitudes
  ) x
  GROUP BY cliente_id
) a ON a.cliente_id = c.cliente_id;

-- D2: las dos medidas de tiempo, histórico frente a MVP.
CREATE VIEW v_kpi_tiempos WITH (security_invoker = true) AS
SELECT 'historico' AS periodo,
       COUNT(*) AS solicitudes,
       COUNT(price_sent_at) AS con_precio,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM first_reply_at - first_message_at) / 3600) AS mediana_horas_primera_respuesta,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM price_sent_at  - first_message_at) / 3600) AS mediana_horas_hasta_precio
FROM hist_cotizaciones
UNION ALL
SELECT 'mvp',
       COUNT(*),
       COUNT(price_sent_at),
       percentile_cont(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM first_reply_at - first_message_at) / 3600),
       percentile_cont(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM price_sent_at  - first_message_at) / 3600)
FROM solicitudes;

CREATE VIEW v_kpi_cierre WITH (security_invoker = true) AS
SELECT 'historico' AS periodo,
       COUNT(*) AS cerradas,
       COUNT(*) FILTER (WHERE estado = 'Ganada') AS ganadas,
       ROUND(100.0 * COUNT(*) FILTER (WHERE estado = 'Ganada') / NULLIF(COUNT(*), 0), 1) AS tasa_cierre_pct
FROM hist_cotizaciones
UNION ALL
SELECT 'mvp',
       COUNT(*),
       COUNT(*) FILTER (WHERE resultado = 'ganada'),
       ROUND(100.0 * COUNT(*) FILTER (WHERE resultado = 'ganada') / NULLIF(COUNT(*), 0), 1)
FROM cierres;

-- =========================================================================
-- Permisos
-- =========================================================================

-- RLS en todas las tablas: anon y authenticated no tienen política, así que no ven nada.
-- La API entra con carsystem_api, que sí tiene política.
DO $$
DECLARE t TEXT;
BEGIN
  FOR t IN SELECT tablename FROM pg_tables WHERE schemaname = 'carsystem' LOOP
    EXECUTE format('ALTER TABLE carsystem.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('CREATE POLICY api ON carsystem.%I TO carsystem_api USING (true) WITH CHECK (true)', t);
  END LOOP;
END $$;

GRANT USAGE ON SCHEMA carsystem TO carsystem_api;
GRANT SELECT ON ALL TABLES IN SCHEMA carsystem TO carsystem_api;
GRANT INSERT, UPDATE ON
  usuarios, sesiones, productos, compatibilidades, existencias, conteos_inventario,
  clientes, solicitudes, solicitud_items, cierres, recordatorios, reglas_precio, meta
TO carsystem_api;
GRANT INSERT ON auditoria, movimientos_stock TO carsystem_api;   -- solo se agregan filas
GRANT DELETE ON sesiones TO carsystem_api;                      -- cerrar sesión
GRANT USAGE ON ALL SEQUENCES IN SCHEMA carsystem TO carsystem_api;
-- hist_*, campanas, festivos, calidad_datos, conocimiento y prompts: solo lectura para la API (se cargan desde archivos).

COMMIT;
