# Modelo en estrella Carsystem (Power BI)

**Archivo:** [supabase/03-estrella.sql](supabase/03-estrella.sql). Se ejecuta después de `01-esquema.sql` y `02-carga.sql`.
**Probado** sobre PostgreSQL con los 9 CSV y con dos solicitudes de prueba del MVP: las 21 relaciones entre hechos y dimensiones quedan completas (ningún hecho sin su dimensión) y los KPI de §6 coinciden con el análisis de [modelo-datos.md](modelo-datos.md). Todavía no se ha probado en un proyecto Supabase.

---

## 1. Qué es y dónde queda

```mermaid
flowchart LR
    A["carsystem<br/>27 tablas normalizadas<br/>la API escribe aquí"] --> B["analitica<br/>6 hechos + 6 dimensiones<br/>vistas en estrella"]
    B --> C["API: /api/kpi/…<br/>solo lectura, JSON"]
    C --> D["Power BI Desktop<br/>conector Web"]
```

- **El modelo normalizado (`carsystem`) se queda.** La API lo necesita para registrar solicitudes, cierres y movimientos sin duplicar datos. La estrella es la capa de lectura del tablero.
- **La estrella son 12 vistas en el esquema `analitica`.** No copian datos: al presionar *Actualizar* en Power BI se ve la última cotización (hito H4).
- **Histórico y MVP van en los mismos hechos,** con la columna `periodo` («Histórico» o «MVP»). Así cada KPI se compara con su línea base en un mismo gráfico. Las tablas siguen separadas en `carsystem` (D3); solo la vista las une.
- **Sin datos personales:** no incluye nombres de clientes ni de empleados (SEC-05, DD-11).
- **Requisito del MVP:** `solicitudes.respuesta_automatica` (nueva en `01-esquema.sql`). La API la pone en `true` cuando el sistema envía el precio sin asesor; de ahí sale KPI-02.

## 2. Hechos

| Hecho | Grano (una fila es…) | Filas tras la carga | Medidas | Para qué |
|---|---|---|---|---|
| `fact_cotizaciones` | Una cotización del histórico o una solicitud del MVP | 96 | `horas_primera_respuesta`, `horas_hasta_precio`, `horas_respuesta_hoja`, `con_precio`, `ganada`, `respuesta_automatica`, `fuera_de_horario`, `referencias`, `unidades`, `valor_cotizado_cop`, `valor_venta_cop` | KPI-01, 02, 03, 04, 07, 08 |
| `fact_lineas_cotizacion` | Una referencia cotizada | 96 | `unidades`, `precio_unitario_cop`, `valor_cop`, `costo_cop`, `es_venta_cruzada`, `ganada` | KPI-06, margen (NEG-14), ventas por producto |
| `fact_interacciones` | Un contacto del histórico | 204 | `contactos`, `entrante`, `fuera_de_horario`, `minutos_primera_respuesta`, `minutos_envio_precio` | Embudo (N8), atribución, horario |
| `fact_recordatorios` | Un recordatorio del MVP | 0 | `enviado`, `recuperada` | KPI-05, KPI-09 (A/B) |
| `fact_movimientos_stock` | Un movimiento de stock | 12 | `unidades`, `valor_costo_cop` | Saldo a cualquier fecha |
| `fact_conteos_inventario` | Una referencia en un conteo | 12 | `stock_registrado`, `stock_fisico`, `diferencia`, `diferencia_absoluta`, `diferencia_valor_cop`, `cuadra`, `dias_hoja_sin_actualizar`, `bajo_minimo_oculto` | Conciliación (D1, INV-01) |

**Atributos que viven en el hecho** (no merecen dimensión propia): `periodo`, `estado`, `motivo_perdida`, `origen`, `motivo`, `resultado_grupo`, `version_ab`, `tipo`. La columna `cotizacion_key` enlaza una cotización con sus líneas, interacciones y recordatorios; no se crea relación entre tablas de hechos en Power BI.

## 3. Dimensiones

| Dimensión | Llave | Filas | Atributos | Miembro «desconocido» |
|---|---|---|---|---|
| `dim_fecha` | `fecha` | 549 (1 jul 2026 – 31 dic 2027) | `anio`, `mes`, `nombre_mes`, `semana_iso`, `dia_semana`, `nombre_dia`, `es_festivo`, `dia_de_atencion`, `etapa` | — |
| `dim_cliente` | `cliente_id` | 13 | `segmento`, `ciudad`, `zona`, `condicion_pago`, `dias_credito`, `autoriza_datos`, `vehiculo_marca`, `especialidad`, `primer_contacto` | `SIN-CLIENTE` (53 contactos sin identificar) |
| `dim_producto` | `sku` | 13 | `nombre`, `categoria`, `marca`, `proveedor`, `precio_cop`, `costo_promedio_cop`, `margen_bruto_pct`, `garantia_meses`, `stock_minimo`, `tiempo_reposicion_dias`, `requiere_asesor` | `SIN-REFERENCIA` |
| `dim_canal` | `canal` | 7 | `tipo_canal` | — |
| `dim_campana` | `campana_id` | 6 | `codigo_enlace`, `nombre`, `tipo`, `canal`, `fecha_inicio`, `fecha_fin`, `inversion_cop`, `es_pauta` | `SIN-CAMPANA` |
| `dim_empleado` | `empleado_id` | 10 | `cargo`, `area`, `reporta_a` | `SIN-ASESOR` |

Con el miembro desconocido, ningún hecho queda con llave vacía: Power BI no muestra «(En blanco)» y los totales cuadran con los filtros puestos.

## 4. Matriz de hechos y dimensiones

| Hecho | Fecha | Cliente | Producto | Canal | Campaña | Empleado |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| `fact_cotizaciones` | ✓ | ✓ | | ✓ | ✓ | ✓ |
| `fact_lineas_cotizacion` | ✓ | ✓ | ✓ | | | |
| `fact_interacciones` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `fact_recordatorios` | ✓ | ✓ | | | ✓ | |
| `fact_movimientos_stock` | ✓ | | ✓ | | | |
| `fact_conteos_inventario` | ✓ | | ✓ | | | |

Las seis dimensiones son las mismas para todos los hechos: un filtro de fecha, cliente o campaña sirve en todas las páginas del tablero.

## 5. Diagramas

Generados desde las vistas. Cada estrella muestra sus hechos en el centro y las dimensiones que usan.

#### Estrella de ventas: cotizaciones y sus referencias

```mermaid
erDiagram
    dim_fecha ||--o{ fact_cotizaciones : "fecha"
    dim_cliente ||--o{ fact_cotizaciones : "cliente_id"
    dim_canal ||--o{ fact_cotizaciones : "canal"
    dim_campana ||--o{ fact_cotizaciones : "campana_id"
    dim_empleado ||--o{ fact_cotizaciones : "empleado_id"
    dim_fecha ||--o{ fact_lineas_cotizacion : "fecha"
    dim_cliente ||--o{ fact_lineas_cotizacion : "cliente_id"
    dim_producto ||--o{ fact_lineas_cotizacion : "sku"
    fact_cotizaciones {
        text cotizacion_key PK
        text periodo
        date fecha FK
        text cliente_id FK
        text canal FK
        text campana_id FK
        text empleado_id FK
        text origen
        text estado
        text motivo_perdida
        int referencias
        int unidades
        int valor_cotizado_cop
        int valor_venta_cop
        numeric horas_primera_respuesta
        numeric horas_hasta_precio
        numeric horas_respuesta_hoja
        int con_precio
        int ganada
        int respuesta_automatica
        int fuera_de_horario
    }
    fact_lineas_cotizacion {
        text linea_key PK
        text cotizacion_key
        text periodo
        date fecha FK
        text cliente_id FK
        text sku FK
        int unidades
        int precio_unitario_cop
        int valor_cop
        int costo_cop
        int es_venta_cruzada
        int ganada
    }
    dim_fecha {
        date fecha PK
        int anio
        int mes
        text nombre_mes
        text semana_iso
        int dia_semana
        text nombre_dia
        bool es_festivo
        bool dia_de_atencion
        text etapa
    }
    dim_cliente {
        text cliente_id PK
        text segmento
        text ciudad
        text zona
        text condicion_pago
        smallint dias_credito
        text autoriza_datos
        text vehiculo_marca
        text especialidad
        date primer_contacto
    }
    dim_canal {
        text canal PK
        text tipo_canal
    }
    dim_campana {
        text campana_id PK
        text codigo_enlace
        text nombre
        text tipo
        text canal
        date fecha_inicio
        date fecha_fin
        int inversion_cop
        bool es_pauta
    }
    dim_empleado {
        text empleado_id PK
        text cargo
        text area
        text reporta_a
    }
    dim_producto {
        text sku PK
        text nombre
        text categoria
        text marca
        text proveedor
        int precio_cop
        int costo_promedio_cop
        numeric margen_bruto_pct
        smallint garantia_meses
        int stock_minimo
        smallint tiempo_reposicion_dias
        bool requiere_asesor
    }
```

#### Estrella de atención y seguimiento

```mermaid
erDiagram
    dim_fecha ||--o{ fact_interacciones : "fecha"
    dim_cliente ||--o{ fact_interacciones : "cliente_id"
    dim_canal ||--o{ fact_interacciones : "canal"
    dim_campana ||--o{ fact_interacciones : "campana_id"
    dim_empleado ||--o{ fact_interacciones : "empleado_id"
    dim_producto ||--o{ fact_interacciones : "sku"
    dim_fecha ||--o{ fact_recordatorios : "fecha"
    dim_cliente ||--o{ fact_recordatorios : "cliente_id"
    dim_campana ||--o{ fact_recordatorios : "campana_id"
    fact_interacciones {
        text interaccion_id PK
        date fecha FK
        time hora_entrada
        text cliente_id FK
        text canal FK
        text campana_id FK
        text empleado_id FK
        text sku FK
        text origen
        text motivo
        text resultado_grupo
        text cotizacion_key
        int minutos_primera_respuesta
        int minutos_envio_precio
        int fuera_de_horario
        int entrante
        int contactos
    }
    fact_recordatorios {
        bigint recordatorio_id PK
        text cotizacion_key
        date fecha FK
        text cliente_id FK
        text campana_id FK
        smallint numero
        char version_ab
        int enviado
        int recuperada
    }
    dim_fecha {
        date fecha PK
        int anio
        int mes
        text nombre_mes
        text semana_iso
        int dia_semana
        text nombre_dia
        bool es_festivo
        bool dia_de_atencion
        text etapa
    }
    dim_cliente {
        text cliente_id PK
        text segmento
        text ciudad
        text zona
        text condicion_pago
        smallint dias_credito
        text autoriza_datos
        text vehiculo_marca
        text especialidad
        date primer_contacto
    }
    dim_canal {
        text canal PK
        text tipo_canal
    }
    dim_campana {
        text campana_id PK
        text codigo_enlace
        text nombre
        text tipo
        text canal
        date fecha_inicio
        date fecha_fin
        int inversion_cop
        bool es_pauta
    }
    dim_empleado {
        text empleado_id PK
        text cargo
        text area
        text reporta_a
    }
    dim_producto {
        text sku PK
        text nombre
        text categoria
        text marca
        text proveedor
        int precio_cop
        int costo_promedio_cop
        numeric margen_bruto_pct
        smallint garantia_meses
        int stock_minimo
        smallint tiempo_reposicion_dias
        bool requiere_asesor
    }
```

#### Estrella de inventario

```mermaid
erDiagram
    dim_fecha ||--o{ fact_movimientos_stock : "fecha"
    dim_producto ||--o{ fact_movimientos_stock : "sku"
    dim_fecha ||--o{ fact_conteos_inventario : "fecha"
    dim_producto ||--o{ fact_conteos_inventario : "sku"
    fact_movimientos_stock {
        bigint movimiento_id PK
        date fecha FK
        text sku FK
        text tipo
        int unidades
        int valor_costo_cop
    }
    fact_conteos_inventario {
        int conteo_id PK
        date fecha FK
        text sku FK
        int stock_registrado
        int stock_fisico
        int diferencia
        int diferencia_absoluta
        int diferencia_valor_cop
        int cuadra
        int dias_hoja_sin_actualizar
        int bajo_minimo_oculto
    }
    dim_fecha {
        date fecha PK
        int anio
        int mes
        text nombre_mes
        text semana_iso
        int dia_semana
        text nombre_dia
        bool es_festivo
        bool dia_de_atencion
        text etapa
    }
    dim_producto {
        text sku PK
        text nombre
        text categoria
        text marca
        text proveedor
        int precio_cop
        int costo_promedio_cop
        numeric margen_bruto_pct
        smallint garantia_meses
        int stock_minimo
        smallint tiempo_reposicion_dias
        bool requiere_asesor
    }
```

## 6. KPI: línea base y medida en Power BI

Las líneas base se calcularon con la estrella, sobre el histórico jul–sep 2026.

| KPI | Línea base | Medida (DAX) |
|---|---|---|
| KPI-01 Tiempo de respuesta (D2: las dos) | Primera respuesta **4,0 h**; hasta el precio **4,83 h** | `Mediana primera respuesta = MEDIAN(fact_cotizaciones[horas_primera_respuesta])`<br>`Mediana hasta precio = MEDIAN(fact_cotizaciones[horas_hasta_precio])` |
| KPI-02 Respuestas automáticas | **0 %** | `% automáticas = DIVIDE(SUM(fact_cotizaciones[respuesta_automatica]), COUNTROWS(fact_cotizaciones))` |
| KPI-03 Tasa de cierre | **45,8 %** (44 de 96) | `Tasa de cierre = DIVIDE(SUM(fact_cotizaciones[ganada]), CALCULATE(COUNTROWS(fact_cotizaciones), fact_cotizaciones[estado] <> "Abierta"))` |
| KPI-04 Con origen | **76,0 %** con origen; **28,1 %** con campaña. El canal ya está al 100 % (RD-12) | `% con origen = DIVIDE(CALCULATE(COUNTROWS(fact_cotizaciones), fact_cotizaciones[origen] <> "No registrado"), COUNTROWS(fact_cotizaciones))`<br>`% con campaña = DIVIDE(CALCULATE(COUNTROWS(fact_cotizaciones), fact_cotizaciones[campana_id] <> "SIN-CAMPANA"), COUNTROWS(fact_cotizaciones))` |
| KPI-05 Recuperadas tras recordatorio | Sin registro | `Recuperadas = SUM(fact_recordatorios[recuperada])` |
| KPI-06 Venta cruzada | Sin registro | `Venta cruzada = CALCULATE(SUM(fact_lineas_cotizacion[valor_cop]), fact_lineas_cotizacion[es_venta_cruzada] = 1, fact_lineas_cotizacion[ganada] = 1)` |
| KPI-07 Conversión por segmento | Talleres **48,1 %**; particulares **42,9 %** | `[Tasa de cierre]` con `dim_cliente[segmento]` en el eje |
| KPI-08 ROAS por campaña | CMP-01 **0,09**; CMP-02 **1,81**; CMP-03 a 05 sin inversión | `ROAS = DIVIDE(SUM(fact_cotizaciones[valor_venta_cop]), SUM(dim_campana[inversion_cop]))`<br>`Costo por venta = DIVIDE(SUM(dim_campana[inversion_cop]), SUM(fact_cotizaciones[ganada]))` |
| KPI-09 Conversión A/B del recordatorio | Sin registro | `Conversión recordatorio = DIVIDE(SUM(fact_recordatorios[recuperada]), SUM(fact_recordatorios[enviado]))` con `fact_recordatorios[version_ab]` en el eje |

Otras medidas útiles, con su valor actual:

| Medida | Valor | DAX |
|---|---|---|
| Ventas | $ 27.515.000 | `Ventas = SUM(fact_cotizaciones[valor_venta_cop])` |
| Margen cotizado / vendido | 33,0 % / 32,4 % | `Margen = DIVIDE(SUM(fact_lineas_cotizacion[valor_cop]) - SUM(fact_lineas_cotizacion[costo_cop]), SUM(fact_lineas_cotizacion[valor_cop]))` |
| Saldo de stock | 127 unidades | `Saldo = CALCULATE(SUM(fact_movimientos_stock[unidades]), FILTER(ALL(dim_fecha), dim_fecha[fecha] <= MAX(dim_fecha[fecha])))` |
| Referencias que cuadran en el conteo | 0 de 12 | `Cuadran = SUM(fact_conteos_inventario[cuadra])` |
| Diferencia de inventario | 161 unidades; −$ 8.380.000 a costo promedio | `SUM(fact_conteos_inventario[diferencia_absoluta])`, `SUM(fact_conteos_inventario[diferencia_valor_cop])` |
| Solicitudes fuera de horario | 40 de 96 | `Fuera de horario = SUM(fact_cotizaciones[fuera_de_horario])` |

Para comparar contra la línea base, poner `fact_cotizaciones[periodo]` en la leyenda o como segmentador.

## 7. Conectar Power BI

1. **La API publica cada vista como JSON de solo lectura,** por ejemplo `GET /api/kpi/fact_cotizaciones`. Solo lee el esquema `analitica`. Sin autenticación en local; con token si es pública (DD-11). Ninguna clave queda dentro del `.pbix` (RK-03).
2. **En Power BI Desktop:** *Obtener datos → Web*, una consulta por vista (12 en total).
3. **Relaciones** según la matriz de §4: de cada hecho a cada dimensión, muchos a uno, con filtro en una sola dirección. No se relacionan hechos entre sí.
4. **Marcar `dim_fecha` como tabla de fechas.** Ordenar `nombre_mes` por `mes` y `nombre_dia` por `dia_semana`.
5. **Crear las medidas de §6.** Al registrar una cotización en el MVP y presionar *Actualizar*, cambian el tiempo de respuesta y los demás KPI (H4).

## 8. Límites que hay que conocer

| Tema | Qué pasa | Qué hacer |
|---|---|---|
| Valor de cotizaciones históricas perdidas | COT-01 no trae precio, así que se valoran al precio de lista vigente. Si gerencia cambia un precio, cambia ese valor. Las ventas usan el valor real de VTA-01 | Aceptable para el MVP. Si importa, guardar el precio de lista en `hist_cotizaciones` al cargar |
| Interacciones | Solo hay histórico: el MVP registra solicitudes, no contactos sueltos | El embudo del MVP empieza en la solicitud |
| Origen en el MVP | Solo «Enlace de campaña» o «Directo»; el histórico tiene 9 orígenes | Comparar con cuidado, o pedir el origen en el formulario |
| Recordatorios | `fact_recordatorios` está vacía hasta que el MVP envíe el primero | KPI-05 y KPI-09 no tienen línea base («sin registro», como dice el enunciado) |
| Festivos | La tabla tiene los de jul–dic 2026 | Agregar los de 2027 si el MVP sigue en uso |
