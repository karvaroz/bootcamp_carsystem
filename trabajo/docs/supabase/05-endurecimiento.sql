-- Endurecimiento de la base tras la batería de ataques. Ver trabajo/docs/seguridad/ataques-base-de-datos.md.
-- Se ejecuta después de 01 a 04. Cierra los ataques que pasaron contra la versión 2:
-- ATK-17 (auditoría falsa), ATK-19/20 (precio bajo costo), ATK-21/22 (tiempos inventados),
-- ATK-24 (recordatorio sin autorización) y ATK-30 (textos sin límite).

BEGIN;
SET LOCAL search_path TO carsystem;

-- =========================================================================
-- ATK-17: la API ya no escribe en la auditoría; solo el trigger, con los permisos del dueño
-- =========================================================================

ALTER FUNCTION fn_auditar() SECURITY DEFINER;
REVOKE INSERT ON auditoria FROM carsystem_api;

-- =========================================================================
-- ATK-19 y ATK-20: ningún precio por debajo del costo más el margen mínimo vigente (BR-01, NEG-14)
-- =========================================================================

CREATE FUNCTION precio_minimo(p_sku TEXT) RETURNS INTEGER
LANGUAGE sql STABLE SET search_path = carsystem, pg_temp AS $$
  SELECT CEIL(e.costo_promedio_cop * (1 + COALESCE((
           SELECT r.porcentaje FROM reglas_precio r
           WHERE r.tipo = 'margen_minimo' AND r.activo
             AND r.vigente_desde <= now() AND (r.vigente_hasta IS NULL OR r.vigente_hasta > now())
           ORDER BY r.vigente_desde DESC LIMIT 1), 0) / 100))::INTEGER
  FROM existencias e WHERE e.sku = p_sku
$$;

CREATE FUNCTION fn_precio_no_bajo_costo() RETURNS trigger
LANGUAGE plpgsql SET search_path = carsystem, pg_temp AS $$
DECLARE
  v_precio INTEGER;
  v_minimo INTEGER := precio_minimo(NEW.sku);
BEGIN
  -- En instrucciones separadas: plpgsql falla si lee una columna que la tabla del trigger no tiene.
  IF TG_TABLE_NAME = 'productos' THEN
    v_precio := NEW.precio_cop;
  ELSE
    v_precio := NEW.precio_unitario;
  END IF;
  IF v_precio IS NOT NULL AND v_minimo IS NOT NULL AND v_precio < v_minimo THEN
    RAISE EXCEPTION 'precio de % por debajo del mínimo permitido (% < %)', NEW.sku, v_precio, v_minimo
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER precio_no_bajo_costo BEFORE UPDATE OF precio_cop ON productos
  FOR EACH ROW EXECUTE FUNCTION fn_precio_no_bajo_costo();
CREATE TRIGGER precio_no_bajo_costo BEFORE INSERT OR UPDATE OF precio_unitario ON solicitud_items
  FOR EACH ROW EXECUTE FUNCTION fn_precio_no_bajo_costo();

-- =========================================================================
-- ATK-21 y ATK-22: las horas del KPI-01 las pone el reloj de la base y no se reescriben
-- =========================================================================

CREATE FUNCTION fn_reloj_solicitudes() RETURNS trigger
LANGUAGE plpgsql SET search_path = carsystem, pg_temp AS $$
DECLARE
  margen CONSTANT INTERVAL := INTERVAL '5 minutes';
  ahora TIMESTAMPTZ := clock_timestamp();
BEGIN
  IF TG_OP = 'UPDATE' THEN
    IF NEW.first_message_at IS DISTINCT FROM OLD.first_message_at THEN
      RAISE EXCEPTION 'la hora de llegada de la solicitud no se puede cambiar' USING ERRCODE = 'check_violation';
    END IF;
    IF OLD.first_reply_at IS NOT NULL AND NEW.first_reply_at IS DISTINCT FROM OLD.first_reply_at THEN
      RAISE EXCEPTION 'la hora de la primera respuesta ya quedó registrada y no se puede cambiar' USING ERRCODE = 'check_violation';
    END IF;
    IF OLD.price_sent_at IS NOT NULL AND NEW.price_sent_at IS DISTINCT FROM OLD.price_sent_at THEN
      RAISE EXCEPTION 'la hora de envío del precio ya quedó registrada y no se puede cambiar' USING ERRCODE = 'check_violation';
    END IF;
  ELSIF abs(EXTRACT(EPOCH FROM NEW.first_message_at - ahora)) > EXTRACT(EPOCH FROM margen) THEN
    RAISE EXCEPTION 'la hora de llegada debe ser la actual (se recibió %)', NEW.first_message_at USING ERRCODE = 'check_violation';
  END IF;
  IF NEW.first_reply_at IS NOT NULL AND (TG_OP = 'INSERT' OR OLD.first_reply_at IS NULL)
     AND abs(EXTRACT(EPOCH FROM NEW.first_reply_at - ahora)) > EXTRACT(EPOCH FROM margen) THEN
    RAISE EXCEPTION 'la hora de la primera respuesta debe ser la actual (se recibió %)', NEW.first_reply_at USING ERRCODE = 'check_violation';
  END IF;
  IF NEW.price_sent_at IS NOT NULL AND (TG_OP = 'INSERT' OR OLD.price_sent_at IS NULL)
     AND abs(EXTRACT(EPOCH FROM NEW.price_sent_at - ahora)) > EXTRACT(EPOCH FROM margen) THEN
    RAISE EXCEPTION 'la hora de envío del precio debe ser la actual (se recibió %)', NEW.price_sent_at USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER reloj BEFORE INSERT OR UPDATE ON solicitudes
  FOR EACH ROW EXECUTE FUNCTION fn_reloj_solicitudes();

-- =========================================================================
-- ATK-24: un recordatorio solo con autorización de seguimiento y sin baja (SEC-11, BR-06)
-- =========================================================================

CREATE FUNCTION fn_recordatorio_autorizado() RETURNS trigger
LANGUAGE plpgsql SET search_path = carsystem, pg_temp AS $$
DECLARE
  s solicitudes%ROWTYPE;
BEGIN
  IF TG_OP = 'UPDATE' AND NOT (NEW.enviado_en IS NOT NULL AND OLD.enviado_en IS NULL) THEN
    RETURN NEW;
  END IF;
  SELECT * INTO s FROM solicitudes WHERE solicitud_id = NEW.solicitud_id;
  IF NOT s.autoriza_seguimiento THEN
    RAISE EXCEPTION 'la solicitud % no autorizó el seguimiento', NEW.solicitud_id USING ERRCODE = 'check_violation';
  END IF;
  IF s.baja_seguimiento_en IS NOT NULL THEN
    RAISE EXCEPTION 'el cliente de la solicitud % se dio de baja del seguimiento', NEW.solicitud_id USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER recordatorio_autorizado BEFORE INSERT OR UPDATE OF enviado_en ON recordatorios
  FOR EACH ROW EXECUTE FUNCTION fn_recordatorio_autorizado();

-- =========================================================================
-- ATK-30: límites a los textos que llegan de afuera
-- =========================================================================

ALTER TABLE solicitudes
  ADD CONSTRAINT mensaje_cliente_largo  CHECK (char_length(mensaje_cliente) <= 2000),
  ADD CONSTRAINT borrador_ia_largo      CHECK (char_length(borrador_ia) <= 4000),
  ADD CONSTRAINT vehiculo_largo         CHECK (char_length(vehiculo_marca) <= 60 AND char_length(vehiculo_linea) <= 60),
  ADD CONSTRAINT idempotency_key_largo  CHECK (char_length(idempotency_key) <= 100);
ALTER TABLE clientes
  ADD CONSTRAINT nombre_largo  CHECK (char_length(nombre) <= 120),
  ADD CONSTRAINT correo_valido CHECK (correo IS NULL OR (char_length(correo) <= 254 AND correo ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'));
ALTER TABLE usuarios
  ADD CONSTRAINT usuario_largo CHECK (char_length(usuario) <= 60),
  ADD CONSTRAINT hash_largo    CHECK (char_length(hash_contrasena) <= 255);

UPDATE meta SET valor = '3' WHERE clave = 'version_esquema';

-- =========================================================================
-- Comprobación: si falta algo, se deshace todo
-- =========================================================================

DO $$
DECLARE
  faltan TEXT[] := ARRAY[]::TEXT[];
BEGIN
  IF NOT (SELECT prosecdef FROM pg_proc WHERE oid = 'carsystem.fn_auditar'::regproc) THEN faltan := faltan || 'fn_auditar SECURITY DEFINER'; END IF;
  IF has_table_privilege('carsystem_api', 'carsystem.auditoria', 'INSERT') THEN faltan := faltan || 'REVOKE INSERT auditoria'; END IF;
  IF (SELECT COUNT(*) FROM pg_trigger WHERE tgname IN ('precio_no_bajo_costo', 'reloj', 'recordatorio_autorizado') AND NOT tgisinternal) <> 4 THEN
    faltan := faltan || 'triggers';
  END IF;
  IF (SELECT COUNT(*) FROM pg_constraint WHERE conname IN ('mensaje_cliente_largo', 'borrador_ia_largo', 'vehiculo_largo', 'idempotency_key_largo',
      'nombre_largo', 'correo_valido', 'usuario_largo', 'hash_largo')) <> 8 THEN
    faltan := faltan || 'límites de texto';
  END IF;
  IF array_length(faltan, 1) > 0 THEN
    RAISE EXCEPTION 'endurecimiento incompleto: %', array_to_string(faltan, ', ');
  END IF;
END $$;

COMMIT;
