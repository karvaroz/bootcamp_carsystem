# Propuesta de limpieza de datos: expediente Carsystem jul–sep 2026

**Estado:** aplicada en [01-esquema.sql](supabase/01-esquema.sql) y [02-carga.sql](supabase/02-carga.sql), y probada sobre PostgreSQL con los 9 CSV (todavía no en un proyecto Supabase). Complementa [modelo-datos.md](modelo-datos.md); los códigos C1…C14 y N1…N8 son sus hallazgos.
**Alcance:** los 9 CSV de `Carsystem_9_Bases_Datos/`. Todas las cifras salen de revisar los archivos con scripts y de la carga de prueba.

---

## 1. Principios

1. **Los CSV originales no se modifican.** Son la evidencia del expediente; la limpieza ocurre al cargar, en [02-carga.sql](supabase/02-carga.sql), y se puede repetir.
2. **Limpiar no es corregir hechos.** Se estandariza formato, tipo y códigos. Un dato dudoso se **marca**; no se reemplaza ni se inventa. Un hueco en la base es un resultado del diagnóstico, no un error que haya que tapar.
3. **Solo se completa con datos del propio expediente,** nunca con supuestos (por ejemplo, la hora de una cotización sale de su interacción). La única excepción son los **festivos oficiales de Colombia** (20 de julio, 7 y 17 de agosto de 2026 en el periodo del expediente, y los de octubre a diciembre para la operación del MVP), porque el expediente dice «domingos y festivos: cerrado» pero no trae el calendario.
4. **El MVP evita que el error vuelva:** cada problema de origen tiene una validación en la entrada (§7).

**Lo que ya está limpio** (verificado en los 9 archivos): no hay espacios sobrantes ni dobles, no hay mezcla de codificaciones ni variantes de escritura («Teléfono» siempre igual), no hay filas duplicadas, todas las llaves cruzan (§2.1 de modelo-datos), cada origen de contacto apunta siempre a la misma campaña y cada PQR coincide en fecha, canal y cliente con la interacción que la registró.

---

## 2. Resumen

| Grupo | Reglas | Dónde quedó | Resultado de la carga de prueba |
|---|---|---|---|
| A. Formato y tipos | 6 | Carga y `CHECK` del esquema | Los 9 archivos cargan sin errores |
| B. Estandarizar valores | 5 | Columnas nuevas en `clientes` e `hist_interacciones` | 6 vehículos y 6 especialidades separados; 204 interacciones en 8 grupos |
| C. Completar con el propio expediente | 6 | Columnas, tabla `festivos`, función `en_horario_atencion` y vistas | 27 cotizaciones con campaña; 70 contactos entrantes fuera de horario |
| D. Marcar sin corregir | 13 | Tabla `calidad_datos` | 43 marcas |
| E. No cargar | 3 | Carga | Sin teléfono ni contacto |
| F. No tocar (y por qué) | 7 | — | — |

---

## 3. A. Formato y tipos (ya aplicado)

| # | Regla | Afecta | Cómo |
|---|---|---|---|
| A1 | Quitar el BOM UTF-8 del primer encabezado | Los 9 archivos | `\copy … HEADER true` salta esa línea |
| A2 | Celda vacía → `NULL` | 9 columnas con vacíos (p. ej. 53 `cliente_id` en interacciones) | `\copy` en formato CSV y `NULLIF(col, '')` |
| A3 | «Sí» / «No» / «No registrado» → booleano; «No registrado» → `NULL` | `autoriza_tratamiento_datos`, `pagada` | `CASE` en la carga |
| A4 | Textos a tipos: enteros, `NUMERIC`, `DATE`, `TIME` | Todas las columnas numéricas y de fecha | Conversión explícita; si un valor no convierte, la carga entera se cancela |
| A5 | Fecha + hora local → instante en UTC | `interacciones.fecha` + `hora_entrada` | `AT TIME ZONE 'America/Bogota'` → `entrada_at` |
| A6 | Listas cerradas de valores | Canal, segmento, estado, motivo, tipo de PQR, categoría | `CHECK` en el esquema: un valor nuevo o mal escrito no entra |

## 4. B. Estandarizar valores

| # | Regla | Afecta | Estado |
|---|---|---|---|
| B1 | Separar `condicion_pago` en tipo y plazo: «Crédito 30 días» → `Crédito` + `dias_credito = 30` | 12 clientes | Aplicado |
| B2 | Partir la compatibilidad en marca, línea, años y motor | 12 productos → 26 filas | Aplicado (C5) |
| B3 | **Separar `vehiculo_o_especialidad`**: en particulares es un vehículo («Renault Sandero 2016» → marca, línea, año); en talleres es una especialidad («Frenos y suspensión») | 12 clientes: 6 y 6 | **Aplicado.** Columnas `vehiculo_marca`, `vehiculo_linea`, `vehiculo_anio` y `especialidad`. Es el vehículo principal y no se usa para validar compras (C6) |
| B4 | **Agrupar `resultado` de las interacciones**: 22 textos distintos, 10 de ellos «Registrada como PQR-xx». `resultado_grupo`: *Cotizó* (96), *Respondió sin cotizar* (32), *Derivó a WhatsApp* (18), *Informó estado* (18), *Dio precio sin registro* (12), *Sin respuesta* (12), *PQR* (10), *Postventa* (6) | 204 interacciones | **Aplicado** como columna calculada; el texto original se conserva. Si aparece un resultado sin grupo, la carga se cancela |
| B5 | **`canal_preferido = 'Google'`** no es un canal sino un origen (C12) | C008, C010 | **Aplicado:** el valor se deja y queda marcado en `calidad_datos` (D-13) |

## 5. C. Completar con el propio expediente

| # | Regla | Resultado | Estado |
|---|---|---|---|
| C-1 | Crear `empleados` (E01…E09) desde 01-nuestra-empresa.md | 9 filas; todas las llaves `asesor_id` y `responsable` cruzan | Aplicado |
| C-2 | Reconstruir las horas de cada cotización desde su interacción de solicitud | 96 con `first_message_at`, 89 con `price_sent_at` | Aplicado (C4) |
| C-3 | Sacar `pqr_id` del texto «Registrada como PQR-xx» | 10 vínculos | Aplicado (C9) |
| C-4 | **Llevar la campaña y el origen a `hist_cotizaciones`** desde la interacción de solicitud | 27 de 96 con campaña; 23 con origen «No registrado» | **Aplicado:** columnas `campana_id` y `origen_contacto`. El ROAS ya no exige unir tres tablas, igual que `solicitudes.campana_id` en el MVP |
| C-5 | **Marcar `fuera_de_horario`** según el horario del expediente (L–V 7:30–18:00, sáb 7:30–13:00, domingos y festivos cerrado) | **70 de 198 contactos entrantes**; **40 de 96 solicitudes de cotización**; 22 contactos en domingo y 6 en festivo. Sin contar festivos serían 66 y 38, la cifra del hallazgo O5 de la propuesta | **Aplicado:** tabla `festivos`, función `en_horario_atencion(fecha_hora)` y vista `v_hist_interacciones`. La misma función sirve para las horas hábiles del MVP (BR-09) |
| C-6 | **`primer_contacto` por cliente** (fecha de su primera interacción, cotización o solicitud) | 12 clientes | **Aplicado** en la vista `v_clientes`. Da una referencia para C009 sin inventarle fecha de registro |

## 6. D. Marcar sin corregir

La tabla `calidad_datos` (`regla`, `tabla`, `registro_id`, `detalle`) la llena la carga con consultas, no con una lista fija: si los datos cambian, las marcas cambian. El dato queda como vino, el problema queda a la vista, y Power BI o el informe de negocio pueden contarlo. La carga de prueba dejó **43 marcas**.

| # | Regla | Registros | Por qué no se corrige |
|---|---|---|---|
| D-1 | Actividad antes de la fecha de registro | **C010:** primera cotización (Q011) el 9 de julio, registro el 14 de julio | No se sabe cuál fecha está mal |
| D-2 | Sin fecha de registro | C009 | No hay fuente para completarla (C-6 da la referencia) |
| D-3 | Sin ciudad ni zona | C012 | No hay fuente |
| D-4 | Tiempo de respuesta anotado, no medido | 96 cotizaciones (`horas_respuesta` en 9 valores fijos) | Es la línea base que cita el enunciado (C1) |
| D-5 | Cotización sin precio registrado | Q004, Q005, Q014, Q031, Q048, Q063, Q077 | Es parte del problema (C3) |
| D-6 | Interacción sin asesor | 16 (3 con cotización) | No se sabe quién atendió |
| D-7 | PQR abierta sin responsable | PQR-08 | Pendiente real del negocio |
| D-8 | Fuera del periodo jul–sep | I0204 (3 de octubre) | Es un seguimiento postventa válido |
| D-9 | Precio publicado distinto al de lista | P01 y P04: «desde $119.000» frente a $ 128.000 de FR-101 | Es lo que se publicó (N7, DOC-COM-06) |
| D-10 | Texto repetido | P02 = P03 y P13 = P21 | Son publicaciones distintas con el mismo texto; no son filas duplicadas |
| D-11 | Métricas de campaña con significado distinto | CMP-03: alcance = contactos de la lista; CMP-04: alcance = vistas del perfil, interacciones = llamadas + rutas; CMP-03 sin clics | No se comparan alcance ni interacciones entre campañas; el ROAS sí es comparable |
| D-12 | Hoja de inventario sin actualizar más de 7 días antes del conteo | RE-502 (25 días, −65 %), MO-201 y FI-601 (18 días, −72 % y −67 %), EL-401 (11 días, −22 %). Las filas actualizadas el día del conteo casi cuadran (MO-202 y EL-402, +1) | Es la evidencia de TES-06; la conciliación (D1) ya prioriza el físico |
| D-13 | `canal_preferido = 'Google'` | C008, C010 | Es lo que dice la ficha; Google es un origen, no un canal (B5) |

## 7. E. No cargar (ya aplicado)

| # | Dato | Motivo |
|---|---|---|
| E1 | `clientes.telefono` | Enmascarado en al menos 5 formatos, no sirve para contactar (C13, SEC-05) |
| E2 | `clientes.contacto` | Nombre de persona más cargo («Wilson Restrepo · propietario»); dato personal que el MVP no necesita |
| E3 | Columnas derivadas: `inventario.diferencia`, `unidades_vendidas_jul_sep`, `producto`, `categoria`; métricas de embudo de `campanas` | Se calculan con vistas; guardarlas permite que se contradigan |

## 8. F. No tocar

| Dato | Por qué se deja como está |
|---|---|
| `motivo_perdida = 'No registrado'` (5 cotizaciones) | Es un hallazgo: nadie supo por qué se perdieron. En el MVP ese valor ya no se permite |
| `origen_contacto = 'No registrado'` (34) | Mide el problema de atribución de Marketing (N5) |
| `stock_registrado` | Se conserva para conciliar (D1) |
| Vehículo del cliente que no coincide con lo que compró (27 de 42) | El cliente puede tener otro vehículo; el MVP pide el vehículo en cada solicitud (C6) |
| `hist_pqr.responsable` distinto del asesor de la interacción (9 de 9) | No es un error: uno recibió el reclamo y otro lo resolvió |
| I0056 e I0057 con la misma fecha y hora | Son dos clientes distintos |
| `campanas.clics` vacío en CMP-03 | Una lista de difusión no tiene clics: es `NULL`, no 0 |

---

## 9. Para que el error no vuelva en el MVP

| Problema de origen | Control en la entrada | Dónde está |
|---|---|---|
| Tiempo anotado a mano (C1) | La hora la pone el sistema al recibir y al enviar el precio | `solicitudes.first_message_at`, `first_reply_at`, `price_sent_at` |
| Motivo «No registrado» | Lista cerrada sin esa opción, obligatoria al perder | `cierres.motivo` |
| Sin origen ni campaña (N5) | El enlace trae `?c=` y la API lo guarda | `solicitudes.campana_id`, `campanas.codigo_enlace` |
| Autorización de datos sin registro (C14) | Casilla obligatoria con fecha | `CHECK (autoriza_datos)` |
| Vehículo ambiguo (C6) | Marca, línea y año en cada solicitud | `solicitudes.vehiculo_*` |
| Precio distinto entre canales (N7) | El precio solo lo calcula la API | BR-01 de T-01 |
| Inventario digitado (C7) | El saldo se calcula con movimientos y nunca queda negativo | `movimientos_stock` y su trigger |
| Teléfonos en varios formatos (C13) | Si el MVP pide teléfono, se valida un solo formato (+57 y 10 dígitos) | Validación de la API |

---

## 10. Cómo revisarla en Supabase

Después de la carga (pasos en [modelo-datos.md §5](modelo-datos.md#5-cómo-subir-las-bases-a-supabase)):

```sql
SELECT regla, tabla, registro_id, detalle FROM carsystem.calidad_datos ORDER BY calidad_id;   -- 43 filas
SELECT resultado_grupo, COUNT(*) FROM carsystem.hist_interacciones GROUP BY 1;                 -- 8 grupos
SELECT COUNT(*) FILTER (WHERE fuera_de_horario) FROM carsystem.v_hist_interacciones;          -- 73 (70 entrantes)
SELECT cliente_id, vehiculo_marca, vehiculo_linea, vehiculo_anio, especialidad, primer_contacto
FROM carsystem.v_clientes;
```
