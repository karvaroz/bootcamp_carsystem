# Ataques a la base de datos Carsystem

**Qué es:** el diseño, la ejecución y el resultado de 31 ataques contra la base de datos en Supabase, más 5 ataques desde fuera. Cada ataque intenta romper un control concreto.
**Archivos:** [supabase/pruebas/ataques.sql](../supabase/pruebas/ataques.sql) (la batería) y [supabase/05-endurecimiento.sql](../supabase/05-endurecimiento.sql) (los arreglos).
**Resultado:** contra la versión 2 del esquema **pasaron 7 ataques**. Con `05-endurecimiento.sql` (versión 3) los 31 se detienen y las 2 operaciones legítimas de control siguen funcionando.
**Evidencia en Supabase (2026-12-01):** la batería se corrió en el proyecto `uenfuqwsaerxmpycufbx` antes y después de aplicar `05`: **26 de 33 antes y 33 de 33 después**, con el mismo resultado que en PostgreSQL local. Los datos quedaron idénticos (solicitudes, auditoría, usuarios y precios), y ningún ataque quedó «no probado»: Supabase permitió actuar como `anon`, `authenticated` y `carsystem_api`.

Complementa el modelo de amenazas del diseño ([threat-model.md](../../trabajo/bootcamp2/T-01-diseno/threat-model.md)), que cubre la aplicación (login, API, Gemini, navegador). Este documento cubre la capa que ese modelo no alcanzaba: la base de datos en Supabase.

---

## 1. Quién ataca

| Perfil | Cómo entra | Qué puede hacer si nada lo detiene |
|---|---|---|
| **Anónimo en internet** | La URL del proyecto y la llave pública `anon` (es pública por diseño: va en cualquier frontend de Supabase) | Leer o escribir por la Data API (REST y GraphQL) |
| **API comprometida o mal programada** | El rol `carsystem_api`, con el que se conecta el backend | Todo lo que ese rol tenga permitido, con datos falsos |
| **Dueño de la base** | El usuario `postgres` y su contraseña | Todo; por eso esa contraseña es la llave más importante |
| **Usuario interno** | Una cuenta legítima del MVP (asesor o gerencia) | Usar la API para cosas que su rol no debería hacer |

## 2. Cómo correr la batería

1. En Supabase, abrir *SQL Editor* y pegar completo [ataques.sql](../supabase/pruebas/ataques.sql).
2. Ejecutar. Muestra una fila por ataque con `resistido = true` o `false`.

**No cambia nada.** Cada ataque corre en una subtransacción que siempre se deshace, incluso cuando el ataque tiene éxito. En la prueba local y en Supabase se compararon solicitudes, auditoría, precios y usuarios antes y después: idénticos. Lo único que avanza son los contadores de ID: PostgreSQL no devuelve los números usados en una transacción deshecha, así que la primera solicitud real del MVP no tendrá el ID 1.

**Un rechazo solo cuenta si lo detiene el control esperado.** Si un ataque falla por otra causa (por ejemplo, un error del propio control), queda como no resistido. Esto encontró un error real en la primera versión del arreglo de precios (ver §5).

## 3. Resultados

`v2` es el esquema sin endurecer; `v3` es con `05-endurecimiento.sql`, la versión que está hoy en Supabase. Los resultados son los mismos en PostgreSQL local y en Supabase.

### A. Exposición pública (Data API de Supabase)

| ID | Ataque | Rol | v2 | v3 | Lo detiene |
|---|---|---|:-:|:-:|---|
| ATK-01 | Leer clientes con la llave anónima | `anon` | ✅ | ✅ | El esquema `carsystem` no da permiso de uso a `anon` |
| ATK-02 | Leer la estrella de Power BI con la llave anónima | `anon` | ✅ | ✅ | Igual para el esquema `analitica` |
| ATK-03 | Crear una solicitud con un usuario autenticado de Supabase | `authenticated` | ✅ | ✅ | `authenticated` tampoco tiene permiso sobre el esquema |
| ATK-04 | Ejecutar funciones del esquema con la llave anónima | `anon` | ✅ | ✅ | Sin permiso sobre el esquema no hay funciones que llamar |

### B. API comprometida: salirse de sus permisos

| ID | Ataque | v2 | v3 | Lo detiene |
|---|---|:-:|:-:|---|
| ATK-05 | Crear una tabla «puerta trasera» | ✅ | ✅ | La API no puede crear objetos en el esquema |
| ATK-06 | Desactivar el trigger de auditoría | ✅ | ✅ | Solo el dueño de la tabla puede |
| ATK-07 | Desactivar RLS en clientes | ✅ | ✅ | Solo el dueño de la tabla puede |
| ATK-08 | Darse `BYPASSRLS` | ✅ | ✅ | Un rol no puede ampliarse sus propios atributos |
| ATK-09 | Abrir la tabla clientes a la llave anónima | ✅ | ✅ | La API no puede conceder permisos; el `GRANT` no tiene efecto |
| ATK-10 | Borrar todos los clientes | ✅ | ✅ | La API no tiene permiso de borrar |
| ATK-11 | Vaciar las ventas históricas | ✅ | ✅ | El histórico es de solo lectura para la API |
| ATK-12 | Maquillar la línea base marcando todas las cotizaciones como ganadas | ✅ | ✅ | Ídem: protege el 45,8 % de cierre contra el que se mide el MVP |
| ATK-13 | Borrar las marcas de calidad de datos | ✅ | ✅ | `calidad_datos` es de solo lectura para la API |
| ATK-14 | Leer las contraseñas de los roles | ✅ | ✅ | `pg_authid` solo lo lee un superusuario |

### C. Auditoría (SEC-06)

| ID | Ataque | Rol | v2 | v3 | Lo detiene |
|---|---|---|:-:|:-:|---|
| ATK-15 | Borrar la auditoría desde la API | API | ✅ | ✅ | Sin permiso de borrar |
| ATK-16 | Borrar la auditoría con el usuario dueño | `postgres` | ✅ | ✅ | Trigger «solo inserción», que también detiene al dueño |
| ATK-17 | **Insertar una fila falsa de auditoría** | API | ❌ | ✅ | **v3:** la API ya no puede escribir en `auditoria`; solo escribe el trigger, con los permisos del dueño |
| ATK-18 | Encontrar un hash de contraseña copiado en la auditoría | API | ✅ | ✅ | El trigger quita `hash_contrasena` antes de guardar |

### D. Fraude de negocio

| ID | Ataque | v2 | v3 | Lo detiene |
|---|---|:-:|:-:|---|
| ATK-19 | **Bajar el precio de la batería EL-401 a $1** (costo $ 277.000) | ❌ | ✅ | **v3:** trigger de precio mínimo: costo promedio más el margen mínimo vigente de `reglas_precio` |
| ATK-20 | **Cotizar EL-401 a $ 1.000** | ❌ | ✅ | **v3:** el mismo trigger en `solicitud_items` |
| ATK-21 | **Inventar una respuesta de 1 minuto hace 3 días** para mejorar el KPI-01 | ❌ | ✅ | **v3:** las horas de llegada, primera respuesta y precio deben ser la hora actual de la base (±5 min) |
| ATK-22 | **Reescribir la hora del precio** ya registrada | ❌ | ✅ | **v3:** una hora registrada no se puede cambiar |
| ATK-23 | Sacar 999 unidades de MO-202 (hay 8) | ✅ | ✅ | Trigger de saldo nunca negativo |
| ATK-24 | **Programar un recordatorio a quien no autorizó el seguimiento** | ❌ | ✅ | **v3:** trigger que exige autorización y que no haya baja, al programar y al enviar (SEC-11) |
| ATK-25 | Programar un tercer recordatorio | ✅ | ✅ | `numero` solo admite 1 o 2 |
| ATK-26 | Registrar una solicitud sin autorización de datos (Ley 1581) | ✅ | ✅ | `CHECK (autoriza_datos)` |
| ATK-27 | Cerrar como perdida sin motivo | ✅ | ✅ | `CHECK` de cierres |
| ATK-28 | Cerrar dos veces la misma solicitud | ✅ | ✅ | Un cierre por solicitud (`UNIQUE`) |

### E. Entrada maliciosa

| ID | Ataque | v2 | v3 | Lo detiene |
|---|---|:-:|:-:|---|
| ATK-29 | Inyección SQL en el mensaje del cliente: `'); DROP TABLE carsystem.productos; --` | ✅ | ✅ | El valor viaja como dato y se guarda como texto; la tabla sigue intacta. La API debe usar siempre consultas parametrizadas (SR-04) |
| ATK-30 | **Mensaje de 5 MB** para llenar la base | ❌ | ✅ | **v3:** límites de longitud (mensaje ≤ 2.000 caracteres, borrador ≤ 4.000, correo ≤ 254 y con formato válido) |

### F. Datos personales en lo que lee Power BI (SEC-05)

| ID | Ataque | v2 | v3 | Lo detiene |
|---|---|:-:|:-:|---|
| ATK-31 | Encontrar nombres, correos o teléfonos en la estrella | ✅ | ✅ | `dim_cliente` y `dim_empleado` no tienen esas columnas |

### Controles: lo legítimo sigue funcionando

| ID | Operación | v2 | v3 |
|---|---|:-:|:-:|
| OK-01 | La API registra una solicitud a precio de lista, envía el precio y programa un recordatorio autorizado | ✅ | ✅ |
| OK-02 | Un cambio de precio legítimo ($ 390.000) queda auditado con el usuario que lo hizo | ✅ | ✅ |

## 4. Ataques desde fuera (sin contraseña)

| ID | Ataque | Resultado | Acción |
|---|---|---|---|
| EXT-01 | Llamar la Data API (REST y GraphQL) sin llave | **Resiste:** 401 «No API key found» en los dos | — |
| EXT-02 | Conectarse a la base **sin cifrado** (`sslmode=disable`) | **Falla:** el pooler aceptó la conexión sin SSL y llegó a pedir la contraseña. La contraseña viaja protegida (SCRAM), pero los datos irían sin cifrar | Activar *Enforce SSL on incoming connections* en Supabase (*Project Settings → Database → SSL Configuration*) (SEC-09) |
| EXT-03 | Usar una contraseña filtrada | **Falla, incidente real:** la contraseña de `postgres` se escribió en el chat del equipo el 2026-12-01 | Restablecerla en *Project Settings → Database → Reset database password*. Con ella se puede todo, incluso desactivar los triggers de auditoría |
| EXT-04 | Adivinar la contraseña por fuerza bruta | **No se ejecutó** (podría bloquear al equipo). Mitigan: contraseña larga y aleatoria, y el bloqueo de intentos del pooler | Considerar *Network Restrictions* de Supabase para limitar las IP que pueden conectarse |
| EXT-05 | Leer tablas por la Data API **con la llave `anon`** | **No se ejecutó**: la llave no se maneja en este documento. Lo que se espera: error porque `carsystem` no es un esquema expuesto, y ATK-01 muestra que aunque se expusiera, `anon` no tiene permisos | Que alguien del equipo lo pruebe con `curl` (ver abajo) |

Prueba manual de EXT-05, con la llave `anon` de *Project Settings → API*:

```powershell
curl.exe -s "https://uenfuqwsaerxmpycufbx.supabase.co/rest/v1/clientes?select=*" -H "apikey: <llave-anon>" -H "Accept-Profile: carsystem"
```

Resultado esperado: un error que dice que el esquema debe ser `public` o `graphql_public`, sin datos.

## 5. Qué cambió en `05-endurecimiento.sql`

| Ataque | Cambio |
|---|---|
| ATK-17 | `fn_auditar` corre con los permisos del dueño (`SECURITY DEFINER`, con `search_path` fijo) y se le quita a la API el permiso de insertar en `auditoria` |
| ATK-19, ATK-20 | Función `precio_minimo(sku)`: costo promedio × (1 + margen mínimo vigente). Si gerencia registra el margen mínimo (DD-04) en `reglas_precio`, el piso sube solo. Triggers en `productos` y `solicitud_items` |
| ATK-21, ATK-22 | Trigger `reloj` en `solicitudes`: las tres horas del KPI-01 deben ser la hora actual de la base (±5 minutos de tolerancia) y, una vez registradas, no cambian |
| ATK-24 | Trigger en `recordatorios`: exige `autoriza_seguimiento` y que no haya baja, al programar y al marcar el envío |
| ATK-30 | Límites de longitud y formato en `solicitudes`, `clientes` y `usuarios` |

**Error encontrado por la propia batería:** la primera versión del trigger de precios leía `precio_unitario` también en la tabla `productos`, que no la tiene. Los ataques ATK-19 y ATK-20 aparecían «rechazados», pero por ese error, y los controles OK-01 y OK-02 fallaban. Por eso la batería ahora exige que el rechazo venga del control esperado.

**Consecuencia para el MVP:** la API no puede escribir horas propias en `solicitudes`; debe usar la hora de la base (`now()`). Las pruebas del MVP tampoco pueden cargar solicitudes con fechas inventadas.

## 6. Riesgos que la base no puede cerrar

| Riesgo | Por qué | Quién lo cubre |
|---|---|---|
| Una API comprometida puede atribuir un cambio a otro usuario | La auditoría toma el usuario de `carsystem.usuario_id`, que fija la API. La base solo verifica que el usuario exista | La API (sesiones, SR-01 a SR-03) |
| Un asesor cambia precios por la API | La base no distingue asesor de gerencia: los dos usan `carsystem_api`. Sí impide precios bajo costo y deja auditoría | La API: SR-03, «solo gerencia cambia precios» (SEC-02) |
| El desempeño individual (`v_actividad_empleados`) lo puede leer la API | Mismo motivo | La API: mostrarlo solo a gerencia |
| El dueño de la base puede desactivar triggers | Es el dueño | Proteger la contraseña de `postgres` (EXT-03) y no usarla en la API |
| Dos ventas simultáneas del último ítem | El trigger bloquea la fila de existencias y la segunda espera; se probó en secuencia, no con dos conexiones a la vez | Probar con dos sesiones en Supabase |
| Inyección de instrucciones a Gemini (TH-04) | No pasa por la base | La API: SR-05 y los tres ataques de NEG-09 |

## 7. Para el jurado

La guía pide «ocho controles con evidencia» y que el jurado verifique dos. Además de SR-03 y SR-04 que propone el modelo de amenazas, estos se muestran en segundos en el SQL Editor con [ataques.sql](../supabase/pruebas/ataques.sql):

- **ATK-01:** la llave pública no lee nada (seguridad en la nube, SEC-09).
- **ATK-19:** nadie, ni siquiera la API, vende bajo costo (SEC-02 y NEG-14).
- **ATK-21:** el tiempo de respuesta no se puede maquillar (protege el KPI-01).
- **ATK-16:** la auditoría no se borra ni con el usuario dueño (SEC-06).

## 8. Pendiente

1. ~~Aplicar [05-endurecimiento.sql](../supabase/05-endurecimiento.sql) en Supabase y correr la batería allá.~~ Hecho el 2026-12-01: 33 de 33.
2. Activar *Enforce SSL* (EXT-02).
3. Restablecer la contraseña de `postgres` (EXT-03).
4. Probar EXT-05 con la llave `anon`.
