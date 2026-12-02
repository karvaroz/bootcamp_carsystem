# Modelo de datos Carsystem: análisis de las 9 bases y modelo para Supabase

**Motor:** Supabase (PostgreSQL), decidido por el equipo (D6). Esto reemplaza ADR-001 (FastAPI + SQLite) para la base de datos; el impacto está en §6.
**Archivos:** [supabase/01-esquema.sql](supabase/01-esquema.sql) (tablas, reglas, vistas y permisos) y [supabase/02-carga.sql](supabase/02-carga.sql) (carga de los 9 CSV). La propuesta de limpieza está en [limpieza-datos.md](limpieza-datos.md) el modelo en estrella para Power BI, en [modelo-estrella.md](modelo-estrella.md) ([supabase/03-estrella.sql](supabase/03-estrella.sql)), y la base de datos de empleados, en [empleados.md](empleados.md) ([supabase/04-empleados.sql](supabase/04-empleados.sql)).
**En Supabase:** los scripts 01 a 05 están aplicados en el proyecto `uenfuqwsaerxmpycufbx` (versión de esquema 3). Los ataques a la base, su arreglo (`05-endurecimiento.sql`) y la evidencia de Supabase (33 de 33 resistidos) están en [seguridad/ataques-base-de-datos.md](seguridad/ataques-base-de-datos.md).
**Probado:** los dos scripts se ejecutaron sobre PostgreSQL (PGlite 0.2.17) con los 9 CSV: la carga cuadra, las reglas rechazan lo que deben y el rol de la API solo hace lo permitido (§3.6). No se ha probado todavía dentro de un proyecto Supabase.

Todas las cifras se calcularon sobre los CSV con scripts; nada se tomó de memoria.

---

## 1. Inventario de archivos

| Archivo | Filas | Llave primaria | Llaves foráneas | Comentario |
|---|---|---|---|---|
| `productos.csv` | 12 | `sku` | — | Precio de lista, marca, compatibilidad en texto libre, proveedor en texto |
| `inventario.csv` | 12 | `sku` | `sku → productos` | 1:1 con productos. Repite `producto` y `categoria`; trae columnas derivadas |
| `clientes.csv` | 12 | `cliente_id` | — | 6 talleres y 6 particulares. Teléfonos enmascarados |
| `cotizaciones.csv` | 96 | `cotizacion_id` | `cliente_id`, `sku` | Una sola referencia por cotización. Sin precio ni hora |
| `ventas.csv` | 44 | `venta_id` | `cotizacion_id` (1:1), `cliente_id`, `sku` | Una venta por cada cotización ganada |
| `interacciones.csv` | 204 | `interaccion_id` | `cliente_id`, `cotizacion_id`, `sku_consultado`, `campana_id`, `asesor_id` | Única tabla con hora y origen del contacto |
| `pqr.csv` | 10 | `pqr_id` | `cliente_id`, `venta_id`, `cotizacion_id`, `sku`, `responsable` | |
| `campanas.csv` | 5 | `campana_id` | — | Métricas agregadas de plataforma y de embudo |
| `publicaciones.csv` | 22 | `post_id` | `campana_id` | Solo Instagram y Facebook |

**Formato:** UTF-8 **con BOM**, separador coma, fin de línea LF, sin salto final, decimales con punto, fechas `AAAA-MM-DD`, horas `HH:MM` (hora de Medellín). Los vacíos vienen como cadena vacía.

**Tabla que falta:** `asesor_id` (INT-01) y `responsable` (SAC-01) usan códigos `E02…E08` que no tienen CSV. Los nueve colaboradores (`E01…E09`) están en [01-nuestra-empresa.md](../../fuentes/expediente-carsystem/01-nuestra-empresa.md); la carga los crea en la tabla `empleados`.

---

## 2. Hallazgos

### 2.1 Integridad: los datos cuadran

- **Cero huérfanos** en las 15 llaves foráneas revisadas.
- **Cotizaciones y ventas cuadran 1:1:** 44 ganadas = 44 ventas, ninguna venta de una cotización perdida. En las 44, `cliente_id`, `sku`, `cantidad` y `fecha` de la venta son **idénticos** a los de su cotización, y `valor_cop = precio_cop × cantidad` en todas (total $ 27.515.000).
- **Interacciones y cotizaciones cuadran 1:1:** las 96 interacciones con motivo «Solicitud de cotización» corresponden una a una con las 96 cotizaciones, con el mismo cliente, referencia, canal y fecha, y `minutos_primera_respuesta = horas_respuesta × 60` en todas.
- **Campañas cuadran:** contactos, cotizaciones, ventas y valor de `campanas.csv` se reproducen exactamente desde `interacciones` + `cotizaciones` + `ventas`; alcance, interacciones, clics y mensajes se reproducen desde `publicaciones` (CMP-01, 02 y 05).
- `inventario.unidades_vendidas_jul_sep` coincide con la suma de `ventas.cantidad` por referencia, y `diferencia = stock_fisico − stock_registrado` en las 12.
- `estado` y `motivo_perdida` son coherentes: ninguna ganada con motivo ni perdida sin motivo.

**Implicación:** buena parte de las columnas son **derivadas o repetidas**. En el modelo se guardan una sola vez y lo demás se calcula con vistas.

### 2.2 Calidad de datos

| # | Hallazgo | Evidencia | Cómo queda en el modelo |
|---|---|---|---|
| C1 | **El tiempo de respuesta es una estimación, no una medida.** `horas_respuesta` solo toma 9 valores (0,4 · 0,8 · 1,2 · 2,5 · 4 · 6,5 · 9 · 14 · 20) | COT-01, TES-02, TES-04 | Se conserva en `hist_cotizaciones.horas_respuesta`; el MVP guarda marcas de tiempo, no horas digitadas |
| C2 | **Se mide el saludo, no el precio.** Mediana hasta la primera respuesta: **4 h**. Mediana hasta el envío del precio: **4 h 50 min** (89 de 96 con dato) | INT-01 | **D2:** se muestran las dos en `v_kpi_tiempos` |
| C3 | **7 cotizaciones nunca registraron precio** (Q004, Q005, Q014, Q031, Q048, Q063, Q077) y las 7 se perdieron | INT-01 | `price_sent_at` admite `NULL` |
| C4 | **La hora exacta de cada cotización se puede reconstruir:** `fecha + hora_entrada` de la interacción, más `minutos_primera_respuesta` y `minutos_envio_precio` | INT-01 ↔ COT-01 | `hist_cotizaciones` guarda `first_message_at`, `first_reply_at` y `price_sent_at`, con los mismos nombres que `solicitudes` del MVP |
| C5 | **Compatibilidad en texto libre** («Mazda 3 (2014–2019); Mazda 2 (2015–2020)…»). 4 referencias sin años (MO-201, RE-502, FI-601, FI-602), RE-502 solo por código de motor y EL-401 sin vehículo («varios modelos, confirmar con asesor») | PRD-01 | Tabla `compatibilidades` con 26 filas partidas a mano; ver D7 |
| C6 | **El vehículo del cliente no sirve para validar.** 27 de las 42 cotizaciones a particulares son de piezas que no aplican a la marca registrada del cliente, y 13 de ellas se vendieron (p. ej., C007, Kia Picanto, compró el radiador RE-501, que es para Spark GT y Beat) | CLI-01 × PRD-01 × COT-01 | El vehículo se pide en cada solicitud (`solicitudes.vehiculo_*`) |
| C7 | **Inventario no confiable:** 284 unidades registradas frente a 127 contadas; 0 de 12 referencias coinciden. Cuatro aparentan estar sobre el mínimo y en el conteo están en o bajo él: FR-101, MO-201, EL-401 y FI-601. MO-202 y EL-402 tienen **más** físico que registrado | INV-01 | **D1:** se cargan los dos en `conteos_inventario`, el saldo arranca en el físico y `v_conciliacion_inventario` muestra la diferencia |
| C8 | **Posibles faltas de stock falsas:** en las 7 pérdidas por «Sin disponibilidad», el conteo del 30 de septiembre supera la cantidad pedida | COT-01 × INV-01 | Indicio débil (el conteo es de otra fecha); apoya calcular el saldo con movimientos en vez de digitarlo |
| C9 | **Vínculo PQR escrito en texto:** la interacción dice «Registrada como PQR-07» en `resultado`, sin columna de llave | INT-01 | La carga lo convierte en `hist_interacciones.pqr_id` (10 vínculos) |
| C10 | **Interacción fuera del trimestre:** I0204 es del 3 de octubre | INT-01 | Se conserva; los filtros del tablero usan fechas, no suponen el trimestre |
| C11 | **Vacíos:** C009 sin `fecha_registro`; C012 sin `ciudad` ni `zona`; 16 interacciones sin asesor (3 de ellas con cotización); PQR-08 abierta y sin responsable; un clic vacío en CMP-03 y en una publicación | Varias | Columnas opcionales; no se inventan valores |
| C12 | **Catálogo de valores inconsistente:** `canal_preferido` incluye «Google», que es un origen y no un canal; `campanas.canal` tiene valores compuestos («Instagram y Facebook»); `condicion_pago` mezcla tipo y plazo («Crédito 30 días») | CLI-01, MKT-01 | Listas cerradas con `CHECK`; `condicion_pago` se separa en tipo y `dias_credito` |
| C13 | **Teléfonos enmascarados en al menos 5 formatos** («+57 310 *** 4521», «311-***-8890», «3001*****8») | CLI-01 | No se cargan, ni tampoco la persona de contacto (minimización, SEC-05; igual que T-01) |
| C14 | **Ley 1581:** 4 de 12 clientes sin autorización registrada (C002, C006, C009, C012), y todos tienen cotizaciones | CLI-01 | `clientes.autoriza_datos` queda `NULL` para ellos; toda solicitud nueva exige `autoriza_datos = true` |

### 2.3 Hallazgos de negocio útiles para el MVP

| # | Hallazgo | Para qué sirve |
|---|---|---|
| N1 | **Margen bruto entre 28 % y 42 %.** Las más estrechas son las eléctricas: EL-401 (28,1 %) y EL-402 (28,0 %). Las de mayor margen, los filtros: FI-601 (42,4 %) y FI-602 (41,8 %) | Regla de margen mínimo (NEG-14, DD-04): un descuento mayor a ~28 % en baterías o alternadores vende bajo costo |
| N2 | **No hay ningún descuento registrado:** toda venta es precio de lista × cantidad, aunque E05 maneja descuentos por taller en su celular (TES-05) | Las reglas por segmento (NEG-11, DD-01) no tienen historia; se definen desde cero y se prueban con los 5 casos de precio |
| N3 | **Cierre por segmento:** talleres 48,1 % (26 de 54), particulares 42,9 % (18 de 42). **Valor:** talleres 59 % ($ 16,4 M), particulares 41 % ($ 11,2 M) | Línea base de KPI-07 (conversión por segmento) |
| N4 | **Cierre por canal:** WhatsApp 51,8 % (29 de 56), correo 66,7 % (4 de 6), mostrador 33,3 %, Instagram 33,3 %, teléfono 30,8 % | Línea base por canal para el tablero |
| N5 | **Solo 27 de 96 cotizaciones (28 %) tienen campaña de origen.** La campaña vive en `interacciones`, no en `cotizaciones`; las ventas no tienen columna de canal y lo heredan de la cotización | El MVP guarda `campana_id` en la solicitud (NEG-01) y `campanas.codigo_enlace` traduce el `?c=` del enlace (D5) |
| N6 | **ROAS:** CMP-01 0,09 (invirtió $ 650.000 y vendió $ 59.000); CMP-02 1,81 ($ 425.000 por venta). CMP-03, 04 y 05 no tienen inversión, así que su ROAS no se puede calcular; CMP-03 (difusión a talleres, sin pauta) es la que más vendió: $ 2.855.000 | Línea base de KPI-08 y del reto de Marketing |
| N7 | **Precio publicado distinto al de lista:** P01 y P04 anuncian pastillas «desde $119.000» y la lista vigente de FR-101 es $ 128.000 | Toda pieza de contenido debe tomar el precio de la API |
| N8 | **53 contactos sin cliente identificado y ninguno llegó a cotización** | Embudo: la mayoría son consultas de Instagram, Facebook y Google que se pierden antes de cotizar |

---

## 3. Modelo relacional (Supabase / PostgreSQL)

### 3.1 Principios

- **Un esquema propio, `carsystem`,** fuera de los esquemas que expone la Data API de Supabase. Las llaves `anon` y `authenticated` no llegan a las tablas; solo la API, con su propio rol (§3.6).
- **Histórico separado de la operación (D3).** Las tablas `hist_*` guardan jul–sep 2026 y la API solo las lee. Las tablas del MVP (`solicitudes`, `cierres`…) arrancan vacías. Las vistas de KPI unen las dos.
- **Inventario conciliado (D1).** Cada conteo guarda el número de la hoja (teórico) y el contado (real). El saldo vigente se calcula con `movimientos_stock` y arranca en el físico: 127 unidades. Un conteo futuro agrega su fila y un movimiento `ajuste_conteo` por la diferencia.
- **Las dos medidas de tiempo (D2):** primera respuesta y envío del precio, con los nombres de T-01 (`first_message_at`, `first_reply_at`, `price_sent_at`), en el histórico y en el MVP.
- **Cada dato se guarda una vez;** lo derivado se calcula con vistas.
- **Fechas y horas en UTC** (`TIMESTAMPTZ`); las horas del expediente se leen como hora de Medellín (`America/Bogota`).
- **Nombres de tablas de [T-01 data-model.md](../bootcamp2/T-01-diseno/data-model.md)** donde ya existían; las diferencias están en §3.5.

### 3.2 Diagramas

Generados desde el esquema después de la carga: 35 tablas, 277 columnas y 52 relaciones. Hay una versión interactiva, con búsqueda y la ficha de cada tabla, en https://claude.ai/artifact/PiqaQ627csu8vkbg5Vc6Uk (privada hasta que se comparta).

Cada diagrama muestra un dominio; las tablas de otros dominios aparecen solo con su nombre. En el extremo de la tabla referida, dos rayas indican que la llave foránea es obligatoria, y raya con círculo que es opcional (puede quedar vacía).

#### Personas y acceso

```mermaid
erDiagram
    empleados |o--o{ empleados : "reporta_a"
    empleados |o--o{ usuarios : "empleado_id"
    usuarios ||--o{ sesiones : "usuario_id"
    usuarios |o--o{ auditoria : "usuario_id"
    empleados ||--o{ accesos : "empleado_id"
    herramientas ||--o{ accesos : "herramienta_id"
    areas ||--o{ empleados : "area"
    empleados ||--o{ responsabilidades : "empleado_id"
    empleados ||--o{ empleado_herramientas : "empleado_id"
    herramientas ||--o{ empleado_herramientas : "herramienta_id"
    etapas_proceso ||--o{ etapa_responsables : "etapa"
    empleados ||--o{ etapa_responsables : "empleado_id"
    empleados ||--o| testimonios : "empleado_id"
    areas {
        text area PK
        text responsabilidad
    }
    empleados {
        text empleado_id PK
        text nombre
        text cargo
        text area FK
        smallint desde "opcional"
        text reporta_a FK "opcional"
        bool externo
        smallint horas_semana "opcional"
    }
    responsabilidades {
        text empleado_id PK,FK
        smallint orden PK
        text descripcion
    }
    testimonios {
        text testimonio_id PK
        text empleado_id UK,FK
        date fecha
        text tema
        text[] evidencias_relacionadas
    }
    herramientas {
        int herramienta_id PK
        text nombre UK
        text tipo
        bool es_personal "opcional"
        text riesgo "opcional"
    }
    empleado_herramientas {
        text empleado_id PK,FK
        int herramienta_id PK,FK
        text detalle "opcional"
    }
    accesos {
        text empleado_id FK,PK
        int herramienta_id FK,PK
        text nivel
        bool compartido "calculada, opcional"
    }
    etapas_proceso {
        smallint etapa PK
        text nombre
        bool participa_cliente
    }
    etapa_responsables {
        smallint etapa PK,FK
        text empleado_id PK,FK
        bool via_grupo
    }
    usuarios {
        bigint usuario_id PK
        text usuario UK
        text hash_contrasena
        text rol
        text empleado_id FK "opcional"
        bool activo
        smallint intentos_fallidos
        timestamptz bloqueado_hasta "opcional"
        timestamptz creado_en
    }
    sesiones {
        text token_hash PK
        bigint usuario_id FK
        timestamptz creada_en
        timestamptz expira_en
    }
    auditoria {
        bigint auditoria_id PK
        bigint usuario_id FK "opcional"
        text accion
        text tabla
        text registro_id "opcional"
        jsonb antes "opcional"
        jsonb despues "opcional"
        timestamptz creado_en
    }
```

#### Catálogo e inventario

```mermaid
erDiagram
    proveedores ||--o{ productos : "proveedor_id"
    usuarios |o--o{ productos : "actualizado_por"
    productos ||--o{ compatibilidades : "sku"
    productos ||--o| existencias : "sku"
    usuarios |o--o{ existencias : "actualizado_por"
    productos ||--o{ conteos_inventario : "sku"
    usuarios |o--o{ conteos_inventario : "registrado_por"
    productos ||--o{ movimientos_stock : "sku"
    conteos_inventario |o--o{ movimientos_stock : "conteo_id"
    usuarios |o--o{ movimientos_stock : "usuario_id"
    cierres |o--o{ movimientos_stock : "cierre_id"
    proveedores {
        int proveedor_id PK
        text nombre UK
    }
    productos {
        text sku PK
        text nombre
        text categoria
        int precio_cop
        text marca
        text referencia_fabricante UK
        text compatibilidad_texto
        text especificacion "opcional"
        smallint garantia_meses
        int proveedor_id FK
        timestamptz actualizado_en
        bigint actualizado_por FK "opcional"
    }
    compatibilidades {
        int compatibilidad_id PK
        text sku FK
        text marca_vehiculo "opcional"
        text linea "opcional"
        smallint anio_desde "opcional"
        smallint anio_hasta "opcional"
        text motor "opcional"
        text nota "opcional"
        bool requiere_asesor
    }
    existencias {
        text sku PK,FK
        text ubicacion
        int stock_minimo
        smallint tiempo_reposicion_dias
        int costo_promedio_cop
        timestamptz actualizado_en
        bigint actualizado_por FK "opcional"
    }
    conteos_inventario {
        int conteo_id PK
        text sku FK
        date fecha_conteo
        int stock_registrado
        int stock_fisico
        int diferencia "calculada, opcional"
        date ultima_actualizacion_hoja "opcional"
        bigint registrado_por FK "opcional"
        text nota "opcional"
    }
    movimientos_stock {
        bigint movimiento_id PK
        text sku FK
        text tipo
        int cantidad
        int conteo_id FK "opcional"
        bigint cierre_id FK "opcional"
        bigint usuario_id FK "opcional"
        text nota "opcional"
        timestamptz creado_en
    }
```

#### Clientes, marketing y operación del MVP

```mermaid
erDiagram
    clientes ||--o{ solicitudes : "cliente_id"
    campanas |o--o{ solicitudes : "campana_id"
    usuarios |o--o{ solicitudes : "asesor_id"
    solicitudes ||--o{ solicitud_items : "solicitud_id"
    productos ||--o{ solicitud_items : "sku"
    solicitudes ||--o| cierres : "solicitud_id"
    usuarios ||--o{ cierres : "usuario_id"
    solicitudes ||--o{ recordatorios : "solicitud_id"
    productos |o--o{ reglas_precio : "sku"
    usuarios |o--o{ reglas_precio : "actualizado_por"
    clientes {
        text cliente_id PK
        text nombre
        text segmento
        text canal_preferido "opcional"
        text ciudad "opcional"
        text zona "opcional"
        date fecha_registro "opcional"
        text vehiculo_marca "opcional"
        text vehiculo_linea "opcional"
        smallint vehiculo_anio "opcional"
        text especialidad "opcional"
        text condicion_pago
        smallint dias_credito
        text correo "opcional"
        bool autoriza_datos "opcional"
        timestamptz autoriza_datos_en "opcional"
        timestamptz creado_en
    }
    campanas {
        text campana_id PK
        text codigo_enlace UK "opcional"
        text nombre
        text canal
        text tipo
        date fecha_inicio
        date fecha_fin
        text objetivo_declarado "opcional"
        int inversion_cop
        int alcance "opcional"
        int interacciones "opcional"
        int clics "opcional"
        int mensajes_recibidos_plataforma "opcional"
        text nota_medicion "opcional"
    }
    festivos {
        date fecha PK
        text nombre
    }
    solicitudes {
        bigint solicitud_id PK
        text cliente_id FK
        text canal
        text campana_id FK "opcional"
        bigint asesor_id FK "opcional"
        text estado
        text mensaje_cliente "opcional"
        text vehiculo_marca "opcional"
        text vehiculo_linea "opcional"
        smallint vehiculo_anio "opcional"
        text urgencia "opcional"
        text borrador_ia "opcional"
        int valor_cotizado "opcional"
        timestamptz vigencia_hasta "opcional"
        timestamptz first_message_at
        timestamptz first_reply_at "opcional"
        timestamptz price_sent_at "opcional"
        bool envio_pendiente
        bool respuesta_automatica
        bool autoriza_datos
        bool autoriza_seguimiento
        timestamptz baja_seguimiento_en "opcional"
        char version_ab "opcional"
        text idempotency_key UK "opcional"
        timestamptz actualizado_en
    }
    solicitud_items {
        bigint item_id PK
        bigint solicitud_id FK
        text sku FK
        int cantidad
        int precio_unitario "opcional"
        bool es_venta_cruzada
    }
    cierres {
        bigint cierre_id PK
        bigint solicitud_id UK,FK
        text resultado
        text motivo "opcional"
        int valor_cop "opcional"
        bigint usuario_id FK
        timestamptz creado_en
    }
    recordatorios {
        bigint recordatorio_id PK
        bigint solicitud_id FK
        smallint numero
        char version_ab
        timestamptz programado_para
        timestamptz enviado_en "opcional"
        bool recuperada
    }
    reglas_precio {
        int regla_id PK
        text tipo
        text segmento "opcional"
        text sku FK "opcional"
        numeric porcentaje
        timestamptz vigente_desde
        timestamptz vigente_hasta "opcional"
        bool activo
        timestamptz actualizado_en
        bigint actualizado_por FK "opcional"
    }
    conocimiento {
        int conocimiento_id PK
        text pregunta
        text respuesta
        int version
        bool activo
    }
    prompts {
        int prompt_id PK
        text nombre
        int version
        text texto
        bool activo
    }
    meta {
        text clave PK
        text valor
    }
```

#### Histórico jul–sep 2026 (solo lectura)

```mermaid
erDiagram
    clientes ||--o{ hist_cotizaciones : "cliente_id"
    productos ||--o{ hist_cotizaciones : "sku"
    campanas |o--o{ hist_cotizaciones : "campana_id"
    hist_cotizaciones ||--o| hist_ventas : "cotizacion_id"
    clientes ||--o{ hist_ventas : "cliente_id"
    productos ||--o{ hist_ventas : "sku"
    clientes ||--o{ hist_pqr : "cliente_id"
    hist_ventas |o--o{ hist_pqr : "venta_id"
    hist_cotizaciones |o--o{ hist_pqr : "cotizacion_id"
    productos |o--o{ hist_pqr : "sku"
    empleados |o--o{ hist_pqr : "responsable"
    clientes |o--o{ hist_interacciones : "cliente_id"
    campanas |o--o{ hist_interacciones : "campana_id"
    empleados |o--o{ hist_interacciones : "asesor_id"
    hist_cotizaciones |o--o{ hist_interacciones : "cotizacion_id"
    productos |o--o{ hist_interacciones : "sku_consultado"
    hist_pqr |o--o{ hist_interacciones : "pqr_id"
    campanas ||--o{ hist_publicaciones : "campana_id"
    hist_cotizaciones {
        text cotizacion_id PK
        date fecha
        text cliente_id FK
        text sku FK
        int cantidad
        text canal
        numeric horas_respuesta
        text estado
        text motivo_perdida "opcional"
        text campana_id FK "opcional"
        text origen_contacto "opcional"
        timestamptz first_message_at "opcional"
        timestamptz first_reply_at "opcional"
        timestamptz price_sent_at "opcional"
    }
    hist_ventas {
        text venta_id PK
        text cotizacion_id UK,FK
        date fecha
        text cliente_id FK
        text sku FK
        int cantidad
        int valor_cop
    }
    hist_pqr {
        text pqr_id PK
        date fecha
        text cliente_id FK
        text venta_id FK "opcional"
        text cotizacion_id FK "opcional"
        text sku FK "opcional"
        text tipo
        text canal
        text descripcion
        text estado
        smallint dias_resolucion "opcional"
        text responsable FK "opcional"
    }
    hist_interacciones {
        text interaccion_id PK
        date fecha
        time hora_entrada
        timestamptz entrada_at
        text canal
        text cliente_id FK "opcional"
        text origen_contacto
        text campana_id FK "opcional"
        text asesor_id FK "opcional"
        text motivo
        text cotizacion_id FK "opcional"
        text sku_consultado FK "opcional"
        int minutos_primera_respuesta "opcional"
        int minutos_envio_precio "opcional"
        text resultado
        text pqr_id FK "opcional"
        text resultado_grupo "calculada, opcional"
    }
    hist_publicaciones {
        text post_id PK
        date fecha
        text red
        text formato
        text tema "opcional"
        text texto "opcional"
        text campana_id FK
        bool pagada
        int alcance
        int me_gusta
        int comentarios
        int compartidos
        int guardados
        int interacciones
        int clics_enlace "opcional"
        int mensajes_directos
    }
    calidad_datos {
        int calidad_id PK
        text regla
        text tabla
        text registro_id "opcional"
        text detalle
        timestamptz creado_en
    }
```

### 3.3 Tablas y vistas

| Grupo | Tabla | Origen | Filas tras la carga |
|---|---|---|---|
| Personas y acceso | `empleados` | Expediente (01-nuestra-empresa) | 9 |
| | `areas`, `responsabilidades`, `testimonios` | Expediente; ver [empleados.md](empleados.md) | 5, 32, 9 |
| | `herramientas`, `empleado_herramientas`, `accesos` | Expediente (08-tecnología y perfiles) | 23, 28, 25 |
| | `etapas_proceso`, `etapa_responsables` | Expediente (03-operación comercial) | 9, 32 |
| | `usuarios`, `sesiones` | MVP | 0 |
| | `auditoria` | Triggers (§3.6) | 36 (alta de productos, existencias y conteos) |
| Catálogo e inventario | `proveedores` | `productos.csv` | 6 |
| | `productos` | `productos.csv` | 12 |
| | `compatibilidades` | Texto de `productos.csv`, partido a mano | 26 |
| | `existencias` | `inventario.csv` (ubicación, mínimo, reposición, costo) | 12 |
| | `conteos_inventario` | `inventario.csv` (registrado y físico) | 12 |
| | `movimientos_stock` | Saldo inicial = físico | 12 (127 unidades) |
| Clientes y marketing | `clientes` | `clientes.csv`, sin teléfono ni contacto; vehículo o especialidad separados | 12 |
| | `campanas` | `campanas.csv` | 5 |
| Horario de atención | `festivos` | Calendario oficial de Colombia, jul–dic 2026 (único dato externo) | 8 |
| Operación del MVP | `solicitudes`, `solicitud_items`, `cierres`, `recordatorios`, `reglas_precio`, `conocimiento`, `prompts` | MVP | 0 |
| | `meta` | Carga | 2 (`version_esquema`, `csv_cargados`) |
| Histórico (solo lectura) | `hist_cotizaciones` | `cotizaciones.csv` + horas, campaña y origen de `interacciones.csv` | 96 |
| | `hist_ventas` | `ventas.csv` | 44 |
| | `hist_pqr` | `pqr.csv` | 10 |
| | `hist_interacciones` | `interacciones.csv` + `pqr_id` y `resultado_grupo` | 204 |
| | `hist_publicaciones` | `publicaciones.csv` | 22 |
| | `calidad_datos` | Reglas D-1…D-13 de [limpieza-datos.md](limpieza-datos.md) y D-14…D-16 de [empleados.md](empleados.md) | 46 (43 de la carga + 3 de empleados) |
| Función | `en_horario_atencion(fecha_hora)` | Horario del expediente + `festivos` | — |
| Vistas | `saldo_actual` | Suma de movimientos por referencia | — |
| | `v_hist_interacciones` | Interacciones con `fuera_de_horario` | — |
| | `v_clientes` | Clientes con `primer_contacto` | — |
| | `v_conciliacion_inventario` | Registrado, físico, saldo, bajo mínimo oculto, reorden | — |
| | `v_catalogo` | Lo que ve el cliente: disponible sí/no, sin saldo ni costo | — |
| | `v_kpi_tiempos` | Medianas de primera respuesta y de precio, histórico y MVP | — |
| | `v_kpi_cierre` | Tasa de cierre, histórico y MVP | — |

Valores de las vistas después de la carga: `v_kpi_tiempos` histórico = 4,0 h a la primera respuesta y 4,83 h hasta el precio (89 de 96 con precio); `v_kpi_cierre` histórico = 45,8 %; `v_conciliacion_inventario` = 284 registradas, 127 físicas, 127 de saldo, y bajo mínimo oculto en EL-401, FI-601, FR-101 y MO-201.

### 3.4 Qué cambia frente a los CSV

| CSV | Cambio | Motivo |
|---|---|---|
| `productos.proveedor` | Pasa a tabla `proveedores` | Texto repetido |
| `productos.compatibilidad` | Se conserva como texto y se parte en `compatibilidades` | Búsqueda por marca, línea y año (C5) |
| `inventario.csv` | Se divide en `existencias` (datos fijos), `conteos_inventario` (registrado y físico) y `movimientos_stock` (saldo) | D1 |
| `inventario.producto`, `categoria`, `diferencia`, `unidades_vendidas_jul_sep` | No se guardan; `diferencia` es columna calculada y las unidades vendidas salen de `hist_ventas` | Repetidos o derivados (§2.1) |
| `clientes.condicion_pago` | Tipo (`Contado`/`Crédito`) y `dias_credito` (0, 15, 30) | C12 |
| `clientes.autoriza_tratamiento_datos` | Booleano; «No registrado» → `NULL` | C14 |
| `clientes.telefono`, `contacto` | No se cargan | C13 |
| `clientes.vehiculo_o_especialidad` | Particulares: `vehiculo_marca`, `vehiculo_linea`, `vehiculo_anio`; talleres: `especialidad` | B3 de limpieza-datos |
| `cotizaciones.csv` | `hist_cotizaciones` con las tres horas reconstruidas y la campaña y el origen de su interacción | C4, C-4 |
| `interacciones.fecha` + `hora_entrada` | Se agrega `entrada_at` en UTC; `fuera_de_horario` en `v_hist_interacciones` | Cálculo de tiempos, C-5 |
| `interacciones.resultado` | Se agregan `pqr_id` y `resultado_grupo` (8 grupos) | C9, B4 |
| `publicaciones.pagada` «Sí»/«No» | Booleano | Tipo correcto |

### 3.5 Diferencias con T-01 (`trabajo/bootcamp2/T-01-diseno/data-model.md`)

| Tema | T-01 | Este modelo | Por qué |
|---|---|---|---|
| Motor | SQLite (`carsystem.db`) | Supabase (PostgreSQL) | D6 |
| Empleados | No existe | Tabla `empleados`; `usuarios.empleado_id` la enlaza | Las llaves `asesor_id` y `responsable` del histórico no tenían a dónde apuntar |
| Inventario | `existencias` + `movimientos_stock`, saldo inicial = físico | Lo mismo, más `conteos_inventario` con registrado y físico | D1: guardar los dos y conciliar |
| Proveedor | Texto en `productos` | Tabla `proveedores` | Normalización |
| Histórico | `hist_*` con columnas idénticas al CSV | `hist_*` con las horas reconstruidas, `entrada_at` y `pqr_id` | C4, C9 |
| Tiempo de respuesta | `first_message_at`, `price_sent_at` | Se agrega `first_reply_at` | D2 |
| Autorización Ley 1581 | Texto «Sí» / «No registrado» | Booleano; en `solicitudes` es obligatorio `true` | C14, R1-06 |
| Código de campaña | — | `campanas.codigo_enlace` | D5 |
| Horas hábiles (BR-09) | Regla descrita | Tabla `festivos` y función `en_horario_atencion` | C-5 de limpieza-datos |
| Calidad de datos | — | Tabla `calidad_datos` con 43 marcas | Limpieza: marcar sin corregir |
| Auditoría | La escribe la API | La escriben triggers de la base; la API solo indica el usuario | Nadie puede saltársela (SEC-06) |

### 3.6 Reglas que viven en la base

Probadas con los CSV cargados:

| Regla | Cómo | Resultado de la prueba |
|---|---|---|
| Auditoría de cada cambio (SEC-06) | Triggers en `productos`, `existencias`, `conteos_inventario`, `reglas_precio`, `usuarios`, `solicitudes` y `cierres`. La API ejecuta `SET LOCAL carsystem.usuario_id = '<id>'` en cada transacción | Cada cambio queda con usuario y hora; el hash de la contraseña nunca se copia a la auditoría |
| Auditoría inmutable | Triggers que bloquean `UPDATE`, `DELETE` y `TRUNCATE` | Rechazado: «auditoria es de solo inserción» |
| Saldo nunca negativo | Trigger en `movimientos_stock` que bloquea la fila de `existencias` (dos cierres simultáneos se ordenan) | Rechazado: «saldo insuficiente para MO-202» |
| Perdida exige motivo | `CHECK` en `hist_cotizaciones` y `cierres` | Rechazado |
| Ley 1581 obligatoria | `CHECK (autoriza_datos)` en `solicitudes` | Rechazado |
| Rol de la API (`carsystem_api`) | Lee todo; inserta y actualiza solo las tablas de operación; en `auditoria` y `movimientos_stock` solo inserta; no borra nada salvo sesiones; `hist_*` solo lectura | Rechazado: actualizar `hist_ventas`, borrar `solicitudes`, editar `movimientos_stock` |
| Sin acceso público | RLS activado en todas las tablas, con política solo para `carsystem_api`; el esquema no tiene permisos para `anon` | Rechazado: «permission denied for schema carsystem» |
| Flujo completo | Solicitud → precio enviado → cierre ganado → salida de stock, como `carsystem_api` | Funciona; `v_kpi_tiempos` cambia al registrar la solicitud (hito H4) |

---

## 4. Decisiones

### 4.1 Decididas por el equipo

| # | Decisión | Respuesta | Dónde queda |
|---|---|---|---|
| D1 | ¿Qué existencias carga el MVP? | Cargar ambos, conciliarlos y dar prioridad al físico, que es el real; el registrado es teórico | `conteos_inventario`, saldo inicial = físico, `v_conciliacion_inventario` |
| D2 | ¿Contra qué se compara KPI-01? | Mostrar ambas | `v_kpi_tiempos` |
| D3 | ¿Histórico y MVP en las mismas tablas? | No | Tablas `hist_*` aparte |
| D6 | Motor de base | Supabase | Este documento y `trabajo/docs/supabase/` |

### 4.2 Abiertas

| # | Decisión | Opciones |
|---|---|---|
| D4 | Teléfonos enmascarados | T-01 ya dice no cargarlos y así quedó la carga. Confirmar |
| D5 | Código de campaña | Llenar `campanas.codigo_enlace`: p. ej. `WA-CMP01` → `CMP-01` y el código propio del lanzamiento (NEG-01) |
| D7 | Referencias sin años de compatibilidad (MO-201, FI-601, FI-602), solo con motor (RE-502) o sin vehículo (EL-401) | Hoy quedan con `requiere_asesor = true`: **5 de 12 referencias nunca se cotizan solas**, lo que baja KPI-02 (respuestas automáticas). Gerencia puede cambiar ese valor por fila; EL-401 debe seguir con asesor (polaridad y borne) |
| D8 | ADR-001 y ADR-002 | Hay que reemplazar ADR-001 por un ADR de Supabase y revisar ADR-002: con la base fuera del servidor, Render deja de perder datos (§6) |
| D9 | K-2 dice que el código del MVP se escribe el día del bootcamp | Los dos `.sql` son preparación de datos, como T-01. Si el equipo los considera código, se mueven al repositorio de la mesa ese día |

---

## 5. Cómo subir las bases a Supabase

Se necesita una cuenta de Supabase y las herramientas de cliente de PostgreSQL (`psql`) en el portátil.

1. **Crear el proyecto.** Activar la verificación en dos pasos de la cuenta (SEC-10). Elegir la región más cercana a Medellín. Guardar la contraseña de la base en un gestor de contraseñas: nunca en el repositorio.
2. **Crear el rol de la API.** En el SQL Editor de Supabase, con una clave larga generada al azar que tampoco va al repositorio:
   ```sql
   CREATE ROLE carsystem_api LOGIN PASSWORD '<clave-generada>';
   ```
3. **Crear el esquema.** Pegar y ejecutar [01-esquema.sql](supabase/01-esquema.sql) en el SQL Editor.
4. **Cargar los CSV.** Desde la raíz del repositorio, con la cadena de conexión del proyecto (botón *Connect*; si la red no tiene IPv6, usar la del *Session pooler*):
   ```powershell
   psql "<cadena-de-conexión>" -f trabajo/docs/supabase/02-carga.sql
   ```
   El script carga todo en una sola transacción, comprueba el número de filas de cada tabla y el saldo de 127 unidades, y si algo no cuadra no deja nada.
5. **Crear la estrella para Power BI.** Pegar y ejecutar [03-estrella.sql](supabase/03-estrella.sql) en el SQL Editor (ver [modelo-estrella.md](modelo-estrella.md)). Después, [04-empleados.sql](supabase/04-empleados.sql) para la base de datos de empleados (ver [empleados.md](empleados.md)) y [05-endurecimiento.sql](supabase/05-endurecimiento.sql), que cierra los ataques de [seguridad/ataques-base-de-datos.md](seguridad/ataques-base-de-datos.md). Para comprobarlo, correr [pruebas/ataques.sql](supabase/pruebas/ataques.sql): no cambia nada y muestra si cada ataque se detuvo.
6. **Verificar** en el SQL Editor:
   ```sql
   SELECT * FROM carsystem.v_kpi_tiempos;          -- histórico: 4,0 h y 4,83 h
   SELECT * FROM carsystem.v_conciliacion_inventario;
   ```
7. **Conectar la API.** La API usa la cadena de conexión con el usuario `carsystem_api` en su archivo `.env` (con `sslmode=require`). Ni la llave `anon` ni la `service_role` van al navegador, y el esquema `carsystem` no se agrega a los esquemas expuestos de la Data API.

**Por qué no el importador de CSV de Supabase Studio:** el BOM puede quedar pegado al primer encabezado, las celdas vacías pueden llegar como texto vacío y las tablas creadas en `public` quedan expuestas por la Data API. `\copy` salta el encabezado, lee vacíos como `NULL` y escribe directo en un esquema privado.

---

## 6. Impacto de usar Supabase en lugar de SQLite

| Requisito | Con SQLite (ADR-001) | Con Supabase | Qué hay que hacer |
|---|---|---|---|
| R2-05, R1-03: solo la API abre la base | Solo la API abre `carsystem.db` | Solo la API tiene usuario y clave de la base | Rol `carsystem_api`, esquema privado y RLS (§3.6); documentarlo como evidencia |
| R2-07: los CSV se cargan en el primer arranque | Al crear el archivo | La base vive aparte del portátil | La API revisa `meta.csv_cargados` al arrancar y corre la carga solo si falta |
| R2-08, SEC-07: respaldo y restauración | Copiar el archivo | Exportar e importar con `pg_dump` y `pg_restore` | No depender de los respaldos del plan gratuito: demostrar un respaldo y una restauración propios |
| R1-04, R5-01: un solo comando desde una copia limpia | No necesita nada externo | Necesita la cadena de conexión | Entregar la cadena del usuario de prueba por el formulario docente, nunca en el repositorio; el README explica dónde ponerla |
| R2-13, ADR-002: dónde se publica | Render pierde la base al dormir | La base no se pierde con Render | Reabrir ADR-002 (D8). Render sigue durmiendo tras 15 minutos sin tráfico |
| Disponibilidad hasta el 12/12 | Depende del portátil o la VM | Los proyectos gratuitos de Supabase se pausan tras un tiempo sin actividad | Confirmar el plazo en la página de precios de Supabase y revisar el proyecto antes del 12/12 |
| SEC-09, SEC-14 | — | Conexión cifrada; al terminar, revocar | `sslmode=require`; tras la calificación cambiar la clave de `carsystem_api` y pausar el proyecto |
| R2-11: Power BI | Conector Web a `/api/kpi` | Igual | Power BI sigue leyendo la API, no la base: así ninguna clave queda dentro del `.pbix` (RK-03) |
