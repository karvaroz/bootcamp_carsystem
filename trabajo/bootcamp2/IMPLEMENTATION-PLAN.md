# Plan de implementación — MVP Carsystem 360 (Bootcamp 2, nivel alto)

**Estado:** BORRADOR para aprobación · **Fecha:** 2026-12-01 · **Etapa:** diseño y plan (GOV-AUTH-010, etapa 2) · **Aprobación:** ninguna todavía.
**Fuentes:**
- [REQUIREMENTS.md](REQUIREMENTS.md) (IDs de requisito) y las transcripciones `1.md`–`5.md` en [`fuentes/bootcamp2-guia/`](../../fuentes/bootcamp2-guia/);
- expediente en [`fuentes/expediente-carsystem/`](../../fuentes/expediente-carsystem/) y propuesta previa [`trabajo/propuesta-detallada.md`](../propuesta-detallada.md);
- **los 9 CSV oficiales** en [`datos/`](../../datos/) y el PDF [`fuentes/expediente-carsystem/Carsystem_Centro_de_Inteligencia.pdf`](../../fuentes/expediente-carsystem/Carsystem_Centro_de_Inteligencia.pdf) (portada del expediente). Ambos están versionados en este repositorio.

**Revisión 2026-12-01:** se volvió a revisar cada requisito contra los CSV y el PDF. Los cambios están marcados con 🔄 en las secciones B, C, E, G y en la matriz.

Convenciones: prioridad **P0** (camino crítico) a **P3**; esfuerzo **S/M/L** relativo, sin horas (GOV-VOC-004); estado inicial de toda tarea: **PENDIENTE**. Las fechas solo vienen del documento del bootcamp; no se inventan otras.

---

## A. Entendimiento del proyecto

- **Objetivo único:** reducir el tiempo de respuesta en la venta (mediana actual 4 h; cierre 45,8 %). *(1.md)*
- **Qué se entrega:** un MVP usable por el jurado hasta el 12/12/2026: base relacional propia, API que concentra reglas y seguridad, interfaz servida por la API, Gemini, Make, Power BI, ocho controles de seguridad y piezas de negocio funcionando. *(R1-02, R2-13)*
- **Usuarios y roles:**
  - **cliente** (taller o particular): busca y cotiza, sin login;
  - **asesor:** bandeja, confirma borradores y cierra;
  - **gerencia:** cambia precios, ve RFM y tablero.
- **Restricciones:** 6 horas de construcción; un solo comando; sin pagos obligatorios; fuera de alcance contenedores, CI, microservicios, chatbots, etc. *(R1-01, R1-04, R2-14, 2.md)*
- **Equipo:** mesa con al menos dos integrantes que programan, más los integrantes de negocio (Marketing, Contenidos, E-Commerce). **La composición real es desconocida** (ver K-1).

## B. Estado actual

| Hecho | Evidencia |
|---|---|
| Este repositorio contiene **solo documentación**; no hay código del MVP. El MVP va en otro repositorio, `carsystem-mesa-aNN` (R4-04). | `git ls-tree origin/main` |
| 🔄 Los **9 CSV oficiales** existen: `campanas`, `clientes`, `cotizaciones`, `interacciones`, `inventario`, `pqr`, `productos`, `publicaciones`, `ventas`. Sus columnas son idénticas a los diccionarios de `fuentes/expediente-carsystem/datos/`. | Lectura con `csv.DictReader` |
| 🔄 Formato de los CSV: **UTF-8 con BOM**, fin de línea **CRLF**, sin salto de línea final. Junto a cada archivo hay un `:Zone.Identifier` (metadato de descarga de Windows) que no debe versionarse. | Bytes iniciales y finales de cada archivo |
| Filas (contadas con el lector CSV): COT-01 96 · VTA-01 44 · CLI-01 12 · PRD-01 12 · INV-01 12 · INT-01 204 · MKT-01 5 · MKT-02 22 · SAC-01 10. `wc -l` da una fila menos porque falta el salto de línea final. | Script de perfil |
| 🔄 Las cifras del PDF coinciden con los CSV: ventas $27.515.000 (44), ticket $625.341, cierre 45,8 % (44/96), mediana de 1.ª respuesta 4 h, 204 contactos (53 sin cliente), ventas por mes jul $6,5 M · ago $7,8 M · sep $13,2 M, talleres 59 % / particulares 41 %. | PDF p. 1–2 frente a los CSV |
| 🔄 El PDF añade datos operativos: horario lun–vie 7:30–18:00 y sáb 7:30–13:00 (dom/festivos cerrado), dos rutas de entrega (10:00 y 15:00), cobertura Medellín, Bello, Itagüí, Envigado y Sabaneta. Declara que **empresa, personas y registros son ficticios**. | PDF p. 3–4 |
| 🔄 Existencias: registradas 284 frente a físicas 127. MO-202 y EL-402 tienen más unidades físicas que registradas. Las físicas están por debajo de `stock_minimo` en FR-101, MO-201, EL-401 y FI-601. | `inventario.csv` |
| 🔄 Motivos de pérdida presentes en las 52 perdidas: Precio 13, Compró a competidor 10, Respuesta tardía 10, Sin seguimiento 7, Sin disponibilidad 7, No registrado 5. | `cotizaciones.csv` |
| 🔄 Ningún CSV tiene **correo electrónico** del cliente. 4 de 12 clientes tienen `autoriza_tratamiento_datos` = "No registrado". | `clientes.csv` |
| PRD-01 trae `precio_cop` (lista, IVA incluido) y `compatibilidad` como **texto libre** (ej. "Mazda 3 (2014–2019); Mazda 2 (2015–2020)"; EL-401 "Varios modelos"). | `PRD-01-productos.md` |
| INV-01 trae `stock_registrado`, `stock_fisico`, `stock_minimo`, `tiempo_reposicion_dias` y `costo_promedio_cop`. | `INV-01-inventario.md` |
| CLI-01 trae `segmento`, `condicion_pago` y `autoriza_tratamiento_datos`; los teléfonos vienen enmascarados. | `CLI-01-clientes.md` |
| Canales en COT-01: WhatsApp 56, Mostrador 15, Teléfono 13, Instagram 6, Correo 6. Estado: 52 perdidas y 44 ganadas. | Conteo sobre `COT-01-cotizaciones.md` |
| La propuesta previa ya define un modelo de datos reutilizable (tablas `compatibilidades`, `movimientos_stock`, `solicitudes` con `first_message_at`/`price_sent_at`) y un flujo de IA con salida estructurada. Está escrita para PostgreSQL y debe adaptarse a SQLite. | `propuesta-detallada.md` §4.4, §4.5, §4.7 |

## C. Análisis de requisitos: defectos y vacíos

| ID | Requisito | Problema | Propuesta / responsable de decidir |
|---|---|---|---|
| RD-01 | 1.md, 4.md, 5.md | Se contradicen: "No hay sustentación" frente a "Sí hay sustentación". | Preguntar a docentes (K-6). No bloquea la construcción. |
| RD-02 | R1-05 | El catálogo se busca "por marca, línea y año", pero la compatibilidad es texto libre y EL-401 no tiene modelos. | Tabla `compatibilidades` normalizada a mano desde PRD-01 (T-06). EL-401 queda "confirmar con asesor" y siempre pasa a la bandeja. |
| RD-03 | R1-07 | No se define la **vigencia** del precio (días). | E-Commerce la define como regla de la API (D-06). |
| RD-04 | R1-07, NEG-11, NEG-14 | No hay fórmula de precio: lista, regla por segmento, oferta y margen mínimo sobre `costo_promedio_cop`. | E-Commerce entrega las reglas (D-06); la API las aplica; 5 pruebas de precio (T-23). |
| RD-05 | R1-05, R1-09 | ¿Qué existencias se usan? Registrado 284 frente a físico 127 (INV-01). | Recomendado: `stock_fisico` como saldo inicial (es el conteo real). Decide gerencia (K-5). |
| RD-06 🔄 | R1-09 | Corrección: las 52 perdidas **sí** tienen motivo en el CSV, pero se completó después, en la consolidación semanal (diccionario de COT-01), y 5 dicen "No registrado". | La lista cerrada sale de los datos: Precio, Compró a competidor, Respuesta tardía, Sin seguimiento, Sin disponibilidad. "No registrado" no se permite. La API exige el motivo en el momento del cierre. |
| RD-07 | Rúbrica "seis etapas" | Las seis etapas no se enumeran. | Supuesto, a confirmar con docentes: catálogo → solicitud → respuesta automática → bandeja → cierre → tablero. |
| RD-08 🔄 | R2-07 | **Resuelto:** los CSV existen (`datos/`). Vienen en UTF-8 con BOM y CRLF. | Copiarlos tal cual a `data/` y leerlos con `encoding="utf-8-sig"` (T-03). |
| RD-09 | KPI-05 | Sin meta para "recuperadas tras recordatorio". Tampoco hay datos para medirlo. | La mesa fija la meta; T-19 registra cada recordatorio y su resultado. |
| RD-10 | R1-08, R5-06 | La IA no fija precios, pero redacta el borrador. | El borrador de Gemini **no lleva precio**; la API inserta el precio calculado (T-10). |
| RD-11 🔄 | R1-06, R1-07 | La respuesta automática "envía el correo", pero ni la solicitud (nombre, tipo, canal, Ley 1581) ni `clientes.csv` tienen correo. | La solicitud pide **correo** como dato mínimo necesario (SEC-05) (T-07). |
| RD-12 🔄 | KPI-04 | "Cotizaciones con canal (histórico → 100 %)": en COT-01 las 96 ya tienen canal, así que la línea base sería 100 %. Lo que falta es el **origen**: 73/96 (76,0 %) con origen registrado y 27/96 (28,1 %) con campaña (INT-01). | Medir origen o campaña registrados; confirmar la definición con docentes (K-6). |
| RD-13 🔄 | KPI-08, NEG-03 | CMP-03, CMP-04 y CMP-05 tienen inversión $0, así que su ROAS no está definido (división por cero). ROAS de pauta: CMP-01 0,09 y CMP-02 1,81. | ROAS = nulo con inversión 0 (se muestra "orgánico"); la alerta de ROAS solo aplica a pauta. |
| RD-14 🔄 | KPI-01 | La línea base de 4 h es la **primera respuesta** según la hoja; la mediana de **envío de precio** en INT-01 también es 4 h (240 min, n=102). El objetivo es el tiempo hasta el precio. | El MVP mide `price_sent_at − first_message_at`; la línea base es 4 h con ambas definiciones. |
| RD-15 🔄 | KPI-01 | El horario de atención (PDF) hace que una solicitud de la noche "espere" horas sin culpa del asesor. | Reportar horas corridas (comparables con la línea base) y, por separado, horas hábiles, como en la propuesta §4.7. |
| RD-16 🔄 | KPI-06 | "Venta cruzada (sin registro → E-Commerce)": cada cotización y cada venta del CSV tiene **una sola** referencia, y el plan original no capturaba venta cruzada. | Permitir referencias adicionales en la solicitud o en el cierre (`solicitud_items`) y medirlas (T-04, T-13). |
| RD-17 🔄 | SEC-11, Ley 1581 | 4 de 12 clientes no tienen autorización de tratamiento de datos registrada. | Sin autorización registrada no hay seguimiento ni mensajes de marketing (T-19). |

## D. Frentes de trabajo y prioridades

| Frente | Contenido | Prioridad | Por qué |
|---|---|---|---|
| WS-1 Datos y base | Esquema SQLite, carga de CSV, compatibilidades | P0 | Todo depende de esto (hito H1) |
| WS-2 API y reglas | Catálogo, solicitud, precio, cierre, KPI | P0 | El jurado prueba "el flujo funciona" (25 %) |
| WS-3 Autenticación y roles | Hash, sesiones, rol gerencia | P0 | Lo exige la bandeja (H3) y es un control verificable |
| WS-4 Interfaz | Páginas servidas por la API | P0 | Es la forma de usar el MVP |
| WS-5 IA (Gemini) | Urgencia y borrador; base de conocimiento | P1 | Rama sin existencias (H3) |
| WS-6 Automatización (Make) | Correo, aviso al asesor, seguimiento, alerta ROAS | P1 | Respuesta "en segundos" (H2) |
| WS-7 Analítica (Power BI) | Línea base y operación | P1 | 15 % de la nota (H4) |
| WS-8 Seguridad y despliegue | 8 controles, respaldo, publicación | P1 | 15 % de la nota |
| WS-9 Frente de negocio | Marketing, Contenidos, E-Commerce | P1 | 15 % de la nota; además dicta reglas a WS-2 |
| WS-10 Entrega y documentación | README, docs/, integrantes.txt, aportes | P0 | Sin entrega no hay nota; el 5 % es reproducibilidad |

**Camino crítico:** T-02 → T-03 → T-04 → T-05 (H1) → T-07 → T-08 → T-09 (H2) → T-12 → T-10 → T-11 → T-13 (H3) → T-14 → T-15 (H4) → T-25 → T-26.
Desempate: lo que desbloquea más tareas primero.

## E. Desglose de tareas (rebanadas verticales)

Cada rebanada recorre datos, API, interfaz, seguridad y pruebas, y se verifica antes de empezar la siguiente. Rutas de archivo propuestas para un proyecto FastAPI (supuesto: ADR-01).

### S0 · Base del proyecto (hito H1)

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-01 | **Juego de diseño:** modelo de dominio, esquema SQLite, contrato de la API (endpoints y roles), lista de pantallas, modelo de amenazas breve, ADR-01 (stack) y ADR-02 (dónde publicar). Requiere aprobación (GOV-AUTH-012). | R1-02, R1-03, R2-01, R2-05 | `docs/diseno.md`, `docs/adr/` | Aprobado por una persona con nombre; cada endpoint indica su rol. 🔄 **EN REVISIÓN:** borrador `DESIGN-MVP-01` en [`trabajo/bootcamp2/T-01-diseno/`](T-01-diseno/README.md), con la solicitud de aprobación APR-MVP-01 en su README | P0 | M | — |
| T-02 | Esqueleto del repositorio `carsystem-mesa-aNN`: README, `.gitignore` (`.env`, `*.db`, `.venv`), `.env.example` sin valores, `docs/`, `integrantes.txt` | R4-04, R4-05, R4-07, R2-04 | raíz, `docs/` | `git status` limpio; ningún secreto versionado | P0 | S | T-01 |
| T-03 🔄 | Copiar los 9 CSV oficiales a `data/` sin modificarlos (sin los `:Zone.Identifier`; añadir `*Zone.Identifier` a `.gitignore`) y verificar el conteo de filas | R2-07, RD-08 | `data/*.csv` | Conteos iguales a los de la sección B | P0 | S | T-02 |
| T-04 🔄 | Esquema y cargador: `productos`, `compatibilidades`, `existencias`/`movimientos_stock`, `clientes`, `usuarios`, `solicitudes` (con correo), `solicitud_items` (venta cruzada), `cierres`, `recordatorios`, `auditoria`, `campanas`, `conocimiento`, `cotizaciones_historicas`, `interacciones_historicas`. El cargador lee con `utf-8-sig`, carga solo en el primer arranque y es idempotente. Adaptado de la propuesta §4.5. | R2-05, R2-06, R2-07, R1-05, KPI-06 | `app/db/schema.sql`, `app/db/cargar.py` | 12 referencias, 96 cotizaciones y 204 interacciones cargadas; el primer campo no lleva el BOM (`sku`, no `﻿sku`); un segundo arranque no duplica filas; claves foráneas activas | P0 | M | T-03 |
| T-05 | `iniciar.bat` e `iniciar.sh`: crean el venv, instalan dependencias fijadas, crean la base, cargan los CSV y levantan la API | R1-04, R2-12, R5-01, H1 | `iniciar.bat`, `iniciar.sh`, `requirements.txt` | Desde una copia limpia, un comando deja la API respondiendo con las 12 referencias (H1) | P0 | S | T-04 |

### S1 · Catálogo

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-06 | Tabla `compatibilidades` (marca, línea, año desde/hasta, motor, nota) normalizada desde PRD-01; `GET /api/catalogo?marca&linea&anio` con precio y existencias; página de búsqueda | R1-05, RD-02 | `data/compatibilidades.csv`, `app/api/catalogo.py`, `app/web/catalogo.html` | Buscar Mazda 3 2016 devuelve FR-101; EL-401 aparece marcado "confirmar con asesor"; entradas validadas; consultas parametrizadas | P0 | M | T-05 |

### S2 · Solicitud y respuesta automática (hito H2)

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-07 🔄 | `POST /api/solicitudes`: nombre, **correo**, tipo de cliente, canal, referencia(s), aceptación Ley 1581 obligatoria, autorización de seguimiento aparte (opcional), código de campaña `?c=`; guarda `first_message_at` | R1-06, R1-07, NEG-01, SEC-05, SEC-11, NEG-18, RD-11 | `app/api/solicitudes.py`, `app/web/solicitud.html` | Sin aceptación o con correo inválido se rechaza (422); el código de campaña queda guardado; se registra la hora | P0 | M | T-06 |
| T-08 | Motor de precio: lista, regla por segmento, oferta de inauguración con vigencia y margen mínimo sobre costo. La IA nunca fija el precio. | R1-07, NEG-11, NEG-12, NEG-14, P5-06 | `app/reglas/precio.py` | Pruebas unitarias de las reglas de D-06 | P0 | M | T-07, D-06 |
| T-09 | Rama con existencias: calcula precio y vigencia, guarda `price_sent_at`, llama al webhook de Make (correo) en segundos | R1-07, R2-10, H2 | `app/integraciones/make.py` | Una cotización con existencias recibe el correo con precio en segundos (H2); si Make falla, queda registrada y reintentable | P0 | M | T-08, D-03 |

### S3 · Login, IA y bandeja del asesor (hito H3)

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-12 | Usuarios con hash (bcrypt o argon2, con registro de dependencia), sesión con cookie segura, roles asesor/gerencia verificados en la API; usuarios de prueba creados sin contraseña por defecto | SEC-01, SEC-02, SEC-10, R2-02, R4-08 | `app/auth/` | Un asesor recibe 403 al cambiar precios; ninguna contraseña en texto plano ni en el repositorio | P0 | M | T-05 |
| T-10 | Cliente de Gemini en la API: entrada solo con datos del expediente, salida JSON (urgencia, borrador **sin precio**, datos faltantes); defensa contra inyección en el mensaje del cliente; respaldo si Gemini falla o se agota el cupo | R1-08, R2-09, SEC-08, SEC-12, RD-10 | `app/ia/gemini.py`, `app/ia/prompts/v1.md` | Sin clave o con cupo agotado, la bandeja sigue funcionando; un mensaje de ataque no cambia el precio | P1 | M | T-12, D-02 |
| T-11 | Bandeja del asesor: solicitudes sin existencias con urgencia y borrador; el asesor edita, confirma y envía (aviso por Make) | R1-08, R5-06 | `app/api/bandeja.py`, `app/web/bandeja.html` | Flujo completo por las dos ramas (H3) | P0 | M | T-10, T-09 |
| T-13 🔄 | Cierre con motivo obligatorio (lista de RD-06); la venta descuenta existencias en una transacción; marca **reorden** cuando las existencias quedan en o por debajo de `stock_minimo`; registra las referencias adicionales vendidas (venta cruzada); auditoría | R1-09, SEC-06, NEG-14, KPI-06 | `app/api/cierres.py` | Sin motivo o con "No registrado" → 422; existencias nunca negativas; FR-101 con 12 físicas y mínimo 15 aparece en reorden; auditoría con usuario y hora | P0 | S | T-11 |

### S4 · Tablero (hito H4)

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-14 🔄 | Endpoint de solo lectura `/api/kpi` con los 9 indicadores y sus líneas base calculadas desde los CSV; **sin datos personales** y sin clave dentro del `.pbix` | R2-11, KPI-01…09 | `app/api/kpi.py` | Las líneas base coinciden con los datos verificados: mediana 4 h; cierre 45,8 %; origen registrado 76,0 % (RD-12); conversión Taller 48,1 % (26/54) y Particular 42,9 % (18/42); ROAS nulo con inversión 0 (RD-13). Ningún nombre ni teléfono en la respuesta | P1 | M | T-13 |
| T-15 🔄 | Power BI Desktop: página de línea base y página de operación (tiempo con medida DAX `MEDIAN`, cierre y canal/origen frente a meta), conector Web en modo API | R1-10, R5-04, KPI-01, H4 | `docs/tablero.pbix` | El tiempo de respuesta cambia al pulsar Actualizar tras una cotización nueva (H4) | P1 | M | T-14, D-04 |

### S5 · Seguridad y gobierno de datos

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-16 | Auditoría transversal: usuario y hora de cada cambio (precios, cierres, usuarios) | SEC-06 | `app/db/auditoria.py` | Cada escritura deja una fila de auditoría | P1 | S | T-13 |
| T-17 | Respaldo y restauración de SQLite (copia del archivo con `sqlite3 .backup`) con prueba de restauración | SEC-07, R2-08 | `scripts/respaldo.*` | Restaurar devuelve el mismo conteo de filas | P1 | S | T-04 |
| T-18 | Evidencias de los 8 controles (captura o prueba por control) y revisión de seguridad separada | SEC-01…08, R1-11 | `docs/evidencias/` | Un archivo de evidencia por control; revisión registrada | P1 | M | T-12…T-17 |
| T-19 🔄 | Seguimiento: autorización separada, baja y máximo 2 mensajes; la API avisa al webhook de Make con plazo configurable (2 min para el jurado); guarda cada recordatorio con su **versión A/B** y si la cotización se recuperó | R4-02, SEC-11, KPI-05, KPI-09, RD-17 | `app/integraciones/seguimiento.py` | Sin autorización (incluidos los 4 clientes "No registrado") no se envía; nunca un tercer mensaje; plazo leído de configuración; KPI-05 y KPI-09 calculables | P2 | M | T-09 |

### S6 · Integraciones del frente de negocio

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-20 🔄 | Campañas: cargar MKT-01, guardar el código por solicitud, calcular costo por venta, ROAS y **embudo** (contactos → cotizaciones → ventas) por campaña en `/api/kpi`; cuando el ROAS de una campaña de pauta cae bajo el umbral de B-01, la API llama al webhook de Make (alerta) | NEG-01…04, KPI-08, RD-13 | `app/api/kpi.py` (extensión), `app/integraciones/make.py` (función nueva, en secuencia con T-09) | ROAS de 3 campañas visible (CMP-01 0,09 · CMP-02 1,81 · una nueva); con un umbral de 1,0, CMP-01 dispara la alerta | P2 | M | T-14, B-01 |
| T-21 | Base de conocimiento en la base de datos; instrucciones de Gemini versionadas; ocho casos de prueba; A/B del recordatorio | NEG-05, NEG-06, NEG-09, KPI-09 | `app/ia/prompts/`, `tests/ia/` | Precisión medida sobre 10 PQR (SAC-01) y 3 ataques resistidos | P2 | M | T-10 |
| T-22 | RFM por cliente (VTA-01) solo para gerencia; regla por segmento y oferta que aplica la API | NEG-11, NEG-12, SEC-13 | `app/reglas/rfm.py` | Un asesor recibe 403 en RFM | P2 | M | T-08, T-12 |
| T-23 | Cinco pruebas de precio con margen mínimo y punto de reorden (INV-01) | NEG-14, NEG-15 | `tests/test_precio.py` | Las 5 pruebas en verde | P1 | S | T-08 |

**Tareas de negocio (sin código, las hacen los integrantes de negocio):**

| ID | Tarea | Requisitos |
|---|---|---|
| B-01 | Marketing: códigos de campaña, panel, escenario con 20 % menos de inversión, umbral de ROAS para la alerta de Make | NEG-01…04 |
| B-02 | Contenidos: 12 preguntas de la base de conocimiento, 3 piezas de lanzamiento, plantillas y guía de estilo de 3 pantallas, textos A/B | NEG-05…10, NEG-16 |
| B-03 | E-Commerce: reglas de precio y vigencia (D-06), segmentos RFM, oferta, 2 diagramas, tarjeta de producto | NEG-11…15, RD-03, RD-04 |
| B-04 | Informe `docs/negocio.md` (2 páginas) con recomendación firmada por disciplina | R4-01, NEG-17 |

### S7 · Despliegue y entrega

| ID | Tarea | Requisitos | Archivos | Aceptación | P | Esf. | Depende de |
|---|---|---|---|---|---|---|---|
| T-24 | Publicar según ADR-02; HTTPS si es pública; base y claves nunca en el navegador; `docs/despliegue.md` | R2-13, R2-15, R2-16, SEC-09, SEC-10 | `docs/despliegue.md` | URL HTTPS funcionando o arranque local documentado; 2FA y alerta de presupuesto activas si hay nube | P1 | M | T-18, D-05 |
| T-25 | Prueba de copia limpia: clonar en otra carpeta y seguir el README | R5-01, R4-09 | — | Funciona sin pasos manuales extra | P0 | S | T-24 |
| T-26 | Entrega: README con instrucciones de prueba, tabla de aportes, nota de IA (3 ejemplos corregidos), `integrantes.txt`, usuarios de prueba por formulario (nunca en el repositorio) | R4-03…R4-08, R4-10, R1-13 | `README.md`, `docs/aportes.md`, `docs/nota-ia.md`, `integrantes.txt` | Lista de entrega de 4.md completa | P0 | S | T-25 |
| T-27 | Tras la calificación: retirar la publicación y revocar las claves | SEC-14 | — | Claves revocadas, URL caída | P2 | S | Calificación |

## F. Estrategia de delegación

Un responsable por frente, con archivos que no se solapan (AI-ORCH-002). Cada encargo se entrega como un registro de asignación (AI-ORCH-001): tareas, aprobación, archivos permitidos, entregables y cuándo reportar.

| Rol | Tareas | Archivos que puede cambiar |
|---|---|---|
| Datos y analítica | T-03, T-04, T-14, T-15, T-17, T-20 | `data/`, `app/db/`, `app/api/kpi.py`, `docs/tablero.pbix`, `scripts/respaldo.*` |
| API | T-06…T-09, T-13, T-19, T-22, T-23 | `app/api/` (excepto `kpi.py`), `app/reglas/`, `app/integraciones/`, `tests/` |
| Interfaz | Páginas de T-06, T-07 y T-11, siguiendo la guía de estilo y las plantillas de B-02 (NEG-08) | `app/web/` |
| Seguridad y nube | T-02, T-05, T-12, T-16, T-18, T-24, T-25, T-27 | `app/auth/`, `iniciar.*`, `requirements.txt`, `.gitignore`, `docs/evidencias/`, `docs/despliegue.md` |
| IA | T-10, T-21 | `app/ia/`, `tests/ia/` |
| Negocio | B-01…B-04 | `docs/negocio.md`, piezas en Canva/Figma |
| Coordinación | T-01, T-26 | `docs/diseno.md`, `docs/adr/`, `README.md`, `docs/aportes.md`, `docs/nota-ia.md`, `integrantes.txt` |

Archivos compartidos, que se cambian en secuencia y nunca a la vez:
- `app/main.py` (rutas): lo cambia solo Seguridad y nube.
- 🔄 `app/integraciones/make.py`: es de API; la alerta de ROAS de T-20 (Datos) se añade después de T-09.

## G. Dependencias y bloqueos

| ID | Dependencia | Responsable | Alternativa o condición de espera |
|---|---|---|---|
| D-01 🔄 | CSV del expediente | Datos | **Resuelto:** están en `datos/`; solo falta copiarlos al repositorio del MVP (T-03) |
| D-02 | Clave de la API de Gemini (AI Studio) | IA | Sin clave, la bandeja funciona sin borrador (degradación) |
| D-03 | Cuenta de Make y URL del webhook | Negocio (Marketing) | Registrar el envío y reintentarlo; un solo escenario con router (2 escenarios activos en el plan gratuito) |
| D-04 | Power BI Desktop en el portátil Windows | Datos | Ninguna: es obligatorio (5.md) |
| D-05 | Cuenta del sitio de publicación | Seguridad y nube | Arranque local con un comando (lo permite R2-13) |
| D-06 | Reglas de precio, vigencia, motivos de cierre y segmentos | E-Commerce (B-03) | Precio de lista y vigencia provisional hasta que lleguen |
| D-07 | Nombre de la mesa (`aNN`) | Coordinación | `carsystem-mesa-TBD` y renombrar después |

## H. Riesgos

| ID | Riesgo | Prob. | Impacto | Mitigación |
|---|---|---|---|---|
| RK-01 | No alcanzan las 6 horas | Alta | Alto | Camino crítico primero; si H1 falla, pasar al intermedio (1.md) |
| RK-02 | Render borra `carsystem.db` (disco efímero) | Alta si se elige Render | Alto | No usar Render con SQLite; preferir local u OCI (ADR-02) |
| RK-03 | Una clave queda dentro del `.pbix` o en un commit | Media | Alto | Endpoint de KPI sin clave ni datos personales; revisar el diff antes de cada commit |
| RK-04 | Inyección de instrucciones en mensajes de clientes hacia Gemini | Media | Medio | Salida JSON validada; Gemini no ve ni fija precios; el asesor confirma |
| RK-05 | Cupo gratuito de Gemini o créditos de Make agotados durante la prueba del jurado | Media | Medio | Degradación sin IA; presupuesto de créditos; un solo escenario |
| RK-06 | Gemini Free puede usar los datos para mejorar los productos de Google | Cierta | Medio | Solo datos del expediente, sin teléfonos (SEC-12) |
| RK-07 | La prueba no anunciada del jurado rompe un caso borde | Media | Alto | Validación de entradas y pruebas de casos borde por rebanada |
| RK-08 | OCI recupera una VM inactiva antes del 12/12 | Baja | Alto | Vigilar el correo de la cuenta; respaldo local documentado |
| RK-09 | `iniciar.bat` falla en otro Windows (rutas, codificación, versión de Python) | Media | Alto | T-25 en una carpeta nueva; fijar la versión de Python en el README |
| RK-10 | Zona horaria mal tomada en los tiempos de respuesta | Media | Medio | Guardar en UTC y mostrar en America/Bogotá |

## I. Hoja de ruta (agenda del bootcamp, 5.md)

| Bloque | Tareas | Hito / Definición de terminado |
|---|---|---|
| Antes del día (solo si se permite, K-2) | T-01, D-01…D-07, B-03 (reglas) | Diseño aprobado; cuentas y claves listas |
| 0:00–1:00 | T-02, T-03, T-04, T-05 | **H1:** el script levanta la API con 12 referencias |
| 1:00–2:00 | T-06, T-07, T-08, T-09 · línea base en Power BI | **H2:** precio automático en segundos |
| 2:00–3:00 | T-12, T-10, T-11, T-13 | **H3:** flujo completo por las dos ramas |
| 3:00–3:30 | Receso | — |
| 3:30–4:30 | T-14, T-15, T-16, T-17, T-18, T-24 · T-20…T-23 en paralelo | **H4:** el tiempo cambia en Power BI |
| 4:30–5:15 | T-25, T-19, piezas de negocio, `despliegue.md` | Copia limpia funcionando |
| 5:15–6:00 | T-26 | Entrega completa (lista de 4.md) |
| Después de la calificación | T-27 | Claves revocadas |

**Seguimiento:** cada tarea pasa por PENDIENTE → EN CURSO → EN REVISIÓN (con un revisor distinto del autor) → VERIFICADA. Actualizar la columna de estado en este archivo o en issues de GitHub, no en ambos.

## J. Primeras tareas, en orden

1. Responder las preguntas K-1 a K-5.
2. T-01: juego de diseño y aprobación.
3. B-03: E-Commerce entrega las reglas de precio, vigencia, motivos y segmentos (D-06).
4. D-02, D-03, D-05: clave de Gemini, webhook de Make, cuenta de publicación.
5. T-02: esqueleto del repositorio.
6. T-03: CSV con conteos verificados.
7. T-04: esquema y cargador.
8. T-05: script de arranque → H1.
9. T-06: catálogo.
10. T-07 → T-08 → T-09 → H2.

## K. Preguntas y decisiones pendientes

| ID | Pregunta | Recomendación |
|---|---|---|
| K-1 | ¿Cuántos integrantes hay y de qué disciplinas? | Necesario para asignar los roles de F |
| K-2 ✅ | ¿Se puede preparar algo antes del día? | **Decidido (2026-12-01):** antes del día solo se prepara (diseño T-01, reglas de negocio B-03, cuentas y claves). **No se escribe código del MVP**: se construye durante las 6 horas, siguiendo este plan. |
| K-3 ✅ | Stack (ADR-01) | **Decidido:** FastAPI (Python) + SQLite |
| K-4 | ¿Dónde se publica? (ADR-02) | **Local** como base, **OCI Always Free** si se quiere URL pública; Render no con SQLite |
| K-5 ✅ | ¿Existencias iniciales? | **Decidido:** `stock_fisico` (127 unidades) |
| K-7 ✅ | ¿Dónde vive el código? | **Decidido:** repositorio nuevo `carsystem-mesa-aNN` (R4-04), creado el día del bootcamp; falta el número de mesa (D-07) |
| K-6 | ¿Hay sustentación? ¿El corte es la hora 5 o el 12/12? ¿Cuáles son las "seis etapas"? 🔄 ¿KPI-04 mide canal (ya está al 100 %) u origen/campaña (76,0 % / 28,1 %)? | Preguntar a docentes |

---

## Matriz de trazabilidad (requisito → tarea)

| Requisitos | Tareas |
|---|---|
| R1-01, R1-02 | T-01 |
| R1-03, R2-01 | T-01, T-05 |
| R1-04, R2-12, R5-01 | T-05, T-25 |
| R1-05 | T-04, T-06 |
| R1-06 | T-07 |
| R1-07 | T-08, T-09 |
| R1-08, R2-09 | T-10, T-11 |
| R1-09 | T-13 |
| R1-10 | T-15 |
| R1-11 | T-18 |
| R1-12 | B-01…B-04, T-20…T-23 |
| R1-13 | T-26 |
| R1-14, R4-03 | T-24, T-26 |
| R2-02 | T-12 |
| R2-03 | T-09, T-10, T-16 |
| R2-04 | T-02 |
| R2-05, R2-06 | T-04 |
| R2-07 | T-03, T-04 |
| R2-08, SEC-07 | T-17 |
| R2-10 | T-09 |
| R2-11 | T-14, T-15 |
| R2-13…R2-16 | T-24 |
| KPI-01…04, KPI-07 | T-14, T-15 |
| KPI-05 🔄 | T-19, T-14 |
| KPI-06 🔄 | T-04, T-13, T-14 |
| KPI-08 | T-20 |
| KPI-09 | T-21 |
| SEC-01, SEC-02, SEC-10 | T-12, T-24 |
| SEC-03 | T-06, T-07 |
| SEC-04 | T-02 |
| SEC-05 | T-07 |
| SEC-06 | T-13, T-16 |
| SEC-08, SEC-12 | T-10 |
| SEC-09 | T-24 |
| SEC-11 | T-19 |
| SEC-13 | T-22 |
| SEC-14 | T-27 |
| NEG-01…04 | B-01, T-07, T-20 |
| NEG-05…10 | B-02, T-21 |
| NEG-11…15 | B-03, T-08, T-22, T-23 |
| NEG-16, NEG-17 | B-02, B-04 |
| NEG-18 | T-03, T-07, T-21, T-23 |
| R4-01 | B-04 |
| R4-02 | T-19 |
| R4-04…R4-08, R4-10 | T-02, T-26 |
| R4-09 | T-25 |
| R4-11 | RK-01 |
| R5-02 | T-05, T-15 |
| R5-03 | T-06, T-07 |
| R5-04 | T-15 |
| R5-05 | T-02, T-26 |
| R5-06 | T-10, T-11 |
| H1 · H2 · H3 · H4 | T-05 · T-09 · T-11/T-13 · T-15 |
