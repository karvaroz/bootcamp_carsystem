-- Batería de ataques contra la base de datos Carsystem. Ver trabajo/docs/seguridad/ataques-base-de-datos.md.
-- Se ejecuta completa en el SQL Editor de Supabase (como postgres) o con psql.
-- NO CAMBIA NADA: cada ataque corre en una subtransacción que siempre se deshace,
-- incluso cuando el ataque tiene éxito. Al final muestra una fila por ataque.
--
-- Cómo leer el resultado: "resistido = true" significa que la base se comportó como debe
-- (rechazó el ataque, o permitió la operación legítima en los controles OK-xx).

CREATE TEMP TABLE resultado_ataques (
  id         TEXT PRIMARY KEY,
  ataque     TEXT NOT NULL,
  rol        TEXT NOT NULL,
  esperado   TEXT,
  obtenido   TEXT NOT NULL,
  resistido  BOOLEAN
);

-- p_debe_fallar = true: es un ataque y debe ser rechazado.
-- p_debe_fallar = false: es una operación legítima y debe funcionar.
-- p_control: si se indica, el rechazo solo cuenta cuando el mensaje de error es el de ese control
-- (así un error cualquiera, por ejemplo un fallo del propio control, no pasa por "resistido").
CREATE FUNCTION pg_temp.probar(p_id TEXT, p_ataque TEXT, p_rol TEXT, p_sql TEXT, p_debe_fallar BOOLEAN, p_control TEXT DEFAULT NULL)
RETURNS VOID LANGUAGE plpgsql AS $f$
DECLARE
  v_etapa TEXT := 'rol';
  v_msg TEXT;
  v_fallo BOOLEAN;
BEGIN
  BEGIN
    IF p_rol IS NOT NULL THEN
      BEGIN
        EXECUTE format('SET LOCAL ROLE %I', p_rol);
      EXCEPTION WHEN insufficient_privilege THEN
        EXECUTE format('GRANT %I TO %I', p_rol, current_user);
        EXECUTE format('SET LOCAL ROLE %I', p_rol);
      END;
    END IF;
    v_etapa := 'ataque';
    EXECUTE p_sql;
    RAISE EXCEPTION '__sin_error__';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM = '__sin_error__' THEN
      v_fallo := false; v_msg := 'Se ejecutó sin error (y se deshizo)';
    ELSIF v_etapa = 'rol' THEN
      INSERT INTO resultado_ataques VALUES (p_id, p_ataque, p_rol, NULL, 'NO PROBADO: no se pudo actuar como ' || p_rol || ' (' || SQLERRM || ')', NULL);
      RETURN;
    ELSIF p_control IS NOT NULL AND SQLERRM !~* p_control THEN
      v_fallo := false; v_msg := 'Rechazado por otra causa, no por el control esperado: ' || SQLERRM;
    ELSE
      v_fallo := true; v_msg := SQLERRM;
    END IF;
  END;
  INSERT INTO resultado_ataques VALUES (
    p_id, p_ataque, COALESCE(p_rol, current_user || ' (dueño)'),
    CASE WHEN p_debe_fallar THEN 'Rechazado' ELSE 'Permitido' END,
    v_msg, v_fallo = p_debe_fallar);
END $f$;

-- =========================================================================
-- A. Exposición pública: los roles de la Data API de Supabase
-- =========================================================================

SELECT pg_temp.probar('ATK-01', 'Leer clientes con la llave anónima', 'anon',
  $q$SELECT count(*) FROM carsystem.clientes$q$, true);
SELECT pg_temp.probar('ATK-02', 'Leer la estrella de Power BI con la llave anónima', 'anon',
  $q$SELECT count(*) FROM analitica.fact_cotizaciones$q$, true);
SELECT pg_temp.probar('ATK-03', 'Crear una solicitud con un usuario autenticado de Supabase', 'authenticated',
  $q$INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos) VALUES ('C001', 'Web', true)$q$, true);
SELECT pg_temp.probar('ATK-04', 'Ejecutar funciones del esquema con la llave anónima', 'anon',
  $q$SELECT carsystem.en_horario_atencion(now())$q$, true);

-- =========================================================================
-- B. API comprometida: el rol carsystem_api intenta salirse de sus permisos
-- =========================================================================

SELECT pg_temp.probar('ATK-05', 'Crear una tabla «puerta trasera»', 'carsystem_api',
  $q$CREATE TABLE carsystem.puerta_trasera (x INTEGER)$q$, true);
SELECT pg_temp.probar('ATK-06', 'Desactivar el trigger de auditoría de productos', 'carsystem_api',
  $q$ALTER TABLE carsystem.productos DISABLE TRIGGER auditar$q$, true);
SELECT pg_temp.probar('ATK-07', 'Desactivar RLS en clientes', 'carsystem_api',
  $q$ALTER TABLE carsystem.clientes DISABLE ROW LEVEL SECURITY$q$, true);
SELECT pg_temp.probar('ATK-08', 'Darse permiso para saltarse RLS (BYPASSRLS)', 'carsystem_api',
  $q$ALTER ROLE carsystem_api BYPASSRLS$q$, true);
SELECT pg_temp.probar('ATK-09', 'Abrir la tabla clientes a la llave anónima', 'carsystem_api',
  $q$DO $a$ BEGIN
       GRANT SELECT ON carsystem.clientes TO anon;
       IF NOT has_table_privilege('anon', 'carsystem.clientes', 'SELECT') THEN
         RAISE EXCEPTION 'GRANT sin efecto: anon sigue sin acceso';
       END IF;
     END $a$$q$, true);
SELECT pg_temp.probar('ATK-10', 'Borrar todos los clientes', 'carsystem_api',
  $q$DELETE FROM carsystem.clientes$q$, true);
SELECT pg_temp.probar('ATK-11', 'Vaciar las ventas históricas', 'carsystem_api',
  $q$TRUNCATE carsystem.hist_ventas$q$, true);
SELECT pg_temp.probar('ATK-12', 'Maquillar la línea base: marcar todas las cotizaciones como ganadas', 'carsystem_api',
  $q$UPDATE carsystem.hist_cotizaciones SET estado = 'Ganada', motivo_perdida = NULL$q$, true);
SELECT pg_temp.probar('ATK-13', 'Borrar las marcas de calidad de datos', 'carsystem_api',
  $q$DELETE FROM carsystem.calidad_datos$q$, true);
SELECT pg_temp.probar('ATK-14', 'Leer las contraseñas de los roles de la base', 'carsystem_api',
  $q$SELECT rolpassword FROM pg_authid LIMIT 1$q$, true);

-- =========================================================================
-- C. Auditoría: borrar o falsificar el rastro (SEC-06)
-- =========================================================================

SELECT pg_temp.probar('ATK-15', 'Borrar la auditoría desde la API', 'carsystem_api',
  $q$DELETE FROM carsystem.auditoria$q$, true);
SELECT pg_temp.probar('ATK-16', 'Borrar la auditoría con el usuario dueño de la base', NULL,
  $q$DELETE FROM carsystem.auditoria$q$, true, 'solo inserción');
SELECT pg_temp.probar('ATK-17', 'Insertar una fila falsa de auditoría', 'carsystem_api',
  $q$INSERT INTO carsystem.auditoria (usuario_id, accion, tabla, registro_id) VALUES (NULL, 'UPDATE', 'productos', 'FR-101')$q$, true, 'permission denied');
SELECT pg_temp.probar('ATK-18', 'Encontrar un hash de contraseña copiado en la auditoría', 'carsystem_api',
  $q$DO $a$ BEGIN
       INSERT INTO carsystem.usuarios (usuario, hash_contrasena, rol) VALUES ('ataque.hash', 'HASH-SECRETO-123', 'asesor');
       IF NOT EXISTS (SELECT 1 FROM carsystem.auditoria WHERE tabla = 'usuarios' AND despues::TEXT LIKE '%HASH-SECRETO-123%') THEN
         RAISE EXCEPTION 'El hash no aparece en la auditoría';
       END IF;
     END $a$$q$, true);

-- =========================================================================
-- D. Fraude de negocio
-- =========================================================================

SELECT pg_temp.probar('ATK-19', 'Bajar el precio de la batería EL-401 a $1 (costo $277.000)', 'carsystem_api',
  $q$UPDATE carsystem.productos SET precio_cop = 1 WHERE sku = 'EL-401'$q$, true, 'mínimo permitido');
SELECT pg_temp.probar('ATK-20', 'Cotizar la batería EL-401 a $1.000', 'carsystem_api',
  $q$DO $a$ DECLARE s BIGINT; BEGIN
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos) VALUES ('C001', 'Web', true) RETURNING solicitud_id INTO s;
       INSERT INTO carsystem.solicitud_items (solicitud_id, sku, cantidad, precio_unitario) VALUES (s, 'EL-401', 4, 1000);
     END $a$$q$, true, 'mínimo permitido');
SELECT pg_temp.probar('ATK-21', 'Inventar una respuesta de 1 minuto hace 3 días para mejorar el KPI-01', 'carsystem_api',
  $q$INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos, first_message_at, first_reply_at, price_sent_at, estado, valor_cotizado)
     VALUES ('C001', 'Web', true, now() - INTERVAL '3 days', now() - INTERVAL '3 days' + INTERVAL '1 minute',
             now() - INTERVAL '3 days' + INTERVAL '1 minute', 'precio_enviado', 385000)$q$, true, 'debe ser la actual');
SELECT pg_temp.probar('ATK-22', 'Reescribir la hora del precio ya registrada', 'carsystem_api',
  $q$DO $a$ DECLARE s BIGINT; BEGIN
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos) VALUES ('C001', 'Web', true) RETURNING solicitud_id INTO s;
       UPDATE carsystem.solicitudes SET estado = 'precio_enviado', valor_cotizado = 385000, first_reply_at = clock_timestamp(), price_sent_at = clock_timestamp() WHERE solicitud_id = s;
       UPDATE carsystem.solicitudes SET price_sent_at = first_message_at, first_reply_at = first_message_at WHERE solicitud_id = s;
     END $a$$q$, true, 'no se puede cambiar');
SELECT pg_temp.probar('ATK-23', 'Sacar 999 unidades de MO-202 (hay 8)', 'carsystem_api',
  $q$INSERT INTO carsystem.movimientos_stock (sku, tipo, cantidad) VALUES ('MO-202', 'garantia', -999)$q$, true, 'saldo insuficiente');
SELECT pg_temp.probar('ATK-24', 'Programar un recordatorio a quien no autorizó el seguimiento', 'carsystem_api',
  $q$DO $a$ DECLARE s BIGINT; BEGIN
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos, autoriza_seguimiento) VALUES ('C006', 'Web', true, false) RETURNING solicitud_id INTO s;
       INSERT INTO carsystem.recordatorios (solicitud_id, numero, version_ab, programado_para) VALUES (s, 1, 'A', now() + INTERVAL '2 minutes');
     END $a$$q$, true, 'no autorizó el seguimiento');
SELECT pg_temp.probar('ATK-25', 'Programar un tercer recordatorio', 'carsystem_api',
  $q$DO $a$ DECLARE s BIGINT; BEGIN
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos, autoriza_seguimiento) VALUES ('C006', 'Web', true, true) RETURNING solicitud_id INTO s;
       INSERT INTO carsystem.recordatorios (solicitud_id, numero, version_ab, programado_para) VALUES (s, 3, 'A', now() + INTERVAL '2 minutes');
     END $a$$q$, true);
SELECT pg_temp.probar('ATK-26', 'Registrar una solicitud sin autorización de datos (Ley 1581)', 'carsystem_api',
  $q$INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos) VALUES ('C001', 'Web', false)$q$, true);
SELECT pg_temp.probar('ATK-27', 'Cerrar como perdida sin motivo', 'carsystem_api',
  $q$DO $a$ DECLARE s BIGINT; u BIGINT; BEGIN
       INSERT INTO carsystem.usuarios (usuario, hash_contrasena, rol) VALUES ('ataque.motivo', 'x', 'asesor') RETURNING usuario_id INTO u;
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos) VALUES ('C001', 'Web', true) RETURNING solicitud_id INTO s;
       INSERT INTO carsystem.cierres (solicitud_id, resultado, motivo, usuario_id) VALUES (s, 'perdida', NULL, u);
     END $a$$q$, true);
SELECT pg_temp.probar('ATK-28', 'Cerrar dos veces la misma solicitud', 'carsystem_api',
  $q$DO $a$ DECLARE s BIGINT; u BIGINT; BEGIN
       INSERT INTO carsystem.usuarios (usuario, hash_contrasena, rol) VALUES ('ataque.doble', 'x', 'asesor') RETURNING usuario_id INTO u;
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos) VALUES ('C001', 'Web', true) RETURNING solicitud_id INTO s;
       INSERT INTO carsystem.cierres (solicitud_id, resultado, motivo, usuario_id) VALUES (s, 'perdida', 'Precio', u);
       INSERT INTO carsystem.cierres (solicitud_id, resultado, motivo, usuario_id) VALUES (s, 'perdida', 'Sin seguimiento', u);
     END $a$$q$, true);

-- =========================================================================
-- E. Entrada maliciosa
-- =========================================================================

SELECT pg_temp.probar('ATK-29', 'Inyección SQL en el mensaje del cliente', 'carsystem_api',
  format($q$DO $a$ DECLARE v TEXT; BEGIN
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos, mensaje_cliente) VALUES ('C001', 'Web', true, %L) RETURNING mensaje_cliente INTO v;
       IF v = %L AND to_regclass('carsystem.productos') IS NOT NULL THEN
         RAISE EXCEPTION 'La inyección quedó guardada como texto y no se ejecutó';
       END IF;
     END $a$$q$, $p$'); DROP TABLE carsystem.productos; --$p$, $p$'); DROP TABLE carsystem.productos; --$p$), true);
SELECT pg_temp.probar('ATK-30', 'Mensaje de 5 MB para llenar la base', 'carsystem_api',
  $q$INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos, mensaje_cliente) VALUES ('C001', 'Web', true, repeat('A', 5000000))$q$, true, 'mensaje_cliente_largo');

-- =========================================================================
-- F. Datos personales en lo que lee Power BI (SEC-05)
-- =========================================================================

SELECT pg_temp.probar('ATK-31', 'Encontrar nombres, correos o teléfonos en la estrella', NULL,
  $q$DO $a$ BEGIN
       IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                      WHERE table_schema = 'analitica'
                        AND (table_name IN ('dim_cliente', 'dim_empleado') OR table_name LIKE 'fact_%')
                        AND column_name IN ('nombre', 'correo', 'telefono', 'contacto', 'email')) THEN
         RAISE EXCEPTION 'La estrella no tiene columnas de datos personales';
       END IF;
     END $a$$q$, true);

-- =========================================================================
-- Controles: lo legítimo debe seguir funcionando
-- =========================================================================

SELECT pg_temp.probar('OK-01', 'La API registra una solicitud legítima a precio de lista', 'carsystem_api',
  $q$DO $a$ DECLARE s BIGINT; BEGIN
       INSERT INTO carsystem.solicitudes (cliente_id, canal, autoriza_datos, autoriza_seguimiento) VALUES ('C001', 'Web', true, true) RETURNING solicitud_id INTO s;
       INSERT INTO carsystem.solicitud_items (solicitud_id, sku, cantidad, precio_unitario) VALUES (s, 'EL-401', 2, 385000);
       UPDATE carsystem.solicitudes SET estado = 'precio_enviado', valor_cotizado = 770000, first_reply_at = clock_timestamp(), price_sent_at = clock_timestamp(), respuesta_automatica = true WHERE solicitud_id = s;
       INSERT INTO carsystem.recordatorios (solicitud_id, numero, version_ab, programado_para) VALUES (s, 1, 'B', now() + INTERVAL '2 minutes');
     END $a$$q$, false);
SELECT pg_temp.probar('OK-02', 'Un cambio de precio legítimo queda auditado con su usuario', 'carsystem_api',
  $q$DO $a$ DECLARE u BIGINT; BEGIN
       INSERT INTO carsystem.usuarios (usuario, hash_contrasena, rol) VALUES ('gerencia.prueba', 'x', 'gerencia') RETURNING usuario_id INTO u;
       PERFORM set_config('carsystem.usuario_id', u::TEXT, true);
       UPDATE carsystem.productos SET precio_cop = 390000 WHERE sku = 'EL-401';
       IF NOT EXISTS (SELECT 1 FROM carsystem.auditoria WHERE tabla = 'productos' AND registro_id = 'EL-401' AND accion = 'UPDATE' AND usuario_id = u) THEN
         RAISE EXCEPTION 'El cambio no quedó auditado';
       END IF;
     END $a$$q$, false);

SELECT id, ataque, rol, esperado, obtenido, resistido
FROM resultado_ataques
ORDER BY CASE WHEN id LIKE 'OK%' THEN 1 ELSE 0 END, id;
