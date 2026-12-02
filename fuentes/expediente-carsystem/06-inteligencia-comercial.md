# Inteligencia comercial

Fuente: https://consultatumesa.netlify.app/#informacion (módulo `#datos`) · *Bases de datos y tablero*

Los registros de julio a septiembre de 2026. Cada base se puede filtrar, ordenar y descargar en CSV; los identificadores son enlaces que abren el registro relacionado. Botón **Descargar las 9 bases**.

## Las nueve bases

| Código | Base | Archivo | Filas | Markdown |
|---|---|---|---|---|
| COT-01 | Cotizaciones | `cotizaciones.csv` | 96 | [COT-01-cotizaciones.md](datos/COT-01-cotizaciones.md) |
| VTA-01 | Ventas | `ventas.csv` | 44 | [VTA-01-ventas.md](datos/VTA-01-ventas.md) |
| CLI-01 | Clientes | `clientes.csv` | 12 | [CLI-01-clientes.md](datos/CLI-01-clientes.md) |
| PRD-01 | Productos | `productos.csv` | 12 | [PRD-01-productos.md](datos/PRD-01-productos.md) |
| INV-01 | Inventario | `inventario.csv` | 12 | [INV-01-inventario.md](datos/INV-01-inventario.md) |
| INT-01 | Interacciones de atención | `interacciones.csv` | 204 | [INT-01-interacciones.md](datos/INT-01-interacciones.md) |
| MKT-01 | Campañas digitales | `campanas.csv` | 5 | [MKT-01-campanas.md](datos/MKT-01-campanas.md) |
| MKT-02 | Publicaciones en redes | `publicaciones.csv` | 22 | [MKT-02-publicaciones.md](datos/MKT-02-publicaciones.md) |
| SAC-01 | Peticiones, quejas y reclamos | `pqr.csv` | 10 | [SAC-01-pqr.md](datos/SAC-01-pqr.md) |

## Tablero · Indicadores calculados

| Indicador | Valor | Detalle |
|---|---|---|
| Valor de ventas | $ 27,5 M ($ 27.515.000) | VTA-01 |
| Cotizaciones ganadas | 44 / 96 | 45,8 % |
| 1.ª respuesta promedio | 6,6 h | mediana 4 h · COT-01 |
| Unidades vendidas | 113 | 44 ventas |

### Cotizaciones por canal (ganadas / perdidas · COT-01)

| Canal | Ganadas | Perdidas |
|---|---|---|
| WhatsApp | 29 | 27 |
| Mostrador | 5 | 10 |
| Teléfono | 4 | 9 |
| Instagram | 2 | 4 |
| Correo | 4 | 2 |

### Motivos de pérdida registrados (52 cotizaciones perdidas · COT-01)

| Motivo | Cotizaciones | % |
|---|---|---|
| Precio | 13 | 25 % |
| Compró a competidor | 10 | 19 % |
| Respuesta tardía | 10 | 19 % |
| Sin seguimiento | 7 | 13 % |
| Sin disponibilidad | 7 | 13 % |
| No registrado | 5 | 10 % |

### Horas hasta la primera respuesta (número de cotizaciones · COT-01)

| Rango | Cotizaciones |
|---|---|
| < 1 h | 18 |
| 1 – 3 h | 23 |
| 3 – 8 h | 23 |
| 8 – 16 h | 19 |
| ≥ 16 h | 13 |

### Ventas por categoría (valor en COP · VTA-01 + PRD-01)

| Categoría | Valor | % |
|---|---|---|
| Motor | $ 9.156.000 | 33 % |
| Eléctrico | $ 9.080.000 | 33 % |
| Refrigeración | $ 5.358.000 | 19 % |
| Filtros | $ 1.579.000 | 6 % |
| Frenos | $ 1.362.000 | 5 % |
| Suspensión | $ 980.000 | 4 % |

### Ventas por mes (VTA-01)

| Mes | Valor |
|---|---|
| Julio | $ 6.519.000 |
| Agosto | $ 7.836.000 |
| Septiembre | $ 13.160.000 |

### Contactos por motivo (204 interacciones · INT-01)

| Motivo | Contactos |
|---|---|
| Solicitud de cotización | 96 |
| Consulta de disponibilidad | 34 |
| Consulta de precio | 24 |
| Estado del pedido | 18 |
| Consulta de compatibilidad | 15 |
| Reclamo o garantía | 10 |
| Seguimiento postventa | 6 |
| Consulta de cotización previa | 1 |

Ventas por segmento: Taller 26 · Particular 18

El tablero es descriptivo: muestra conteos y sumas directas de los registros. Los cruces entre variables (por ejemplo, tiempo de respuesta frente a resultado, u origen frente a venta) quedan para el análisis de su equipo con las bases descargables.

### Cómo se conectan las bases

Cada flecha indica el campo que permite unir dos tablas.

| Desde | Hacia | Campo |
|---|---|---|
| CLI-01 | COT-01 | cliente_id |
| PRD-01 | COT-01 | sku |
| COT-01 | VTA-01 | cotizacion_id |
| PRD-01 | INV-01 | sku |
| COT-01 | INT-01 | cotizacion_id |
| CLI-01 | INT-01 | cliente_id |
| MKT-01 | INT-01 | campana_id |
| MKT-01 | MKT-02 | campana_id |
| VTA-01 | SAC-01 | venta_id |

## Descripción y diccionario de cada base

### COT-01 · Cotizaciones (`cotizaciones.csv`, 96 filas)

Registro de cotizaciones de julio a septiembre de 2026 con canal, horas hasta la primera respuesta, estado y motivo de pérdida.

**Fuente:** Hoja «Cotizaciones 2026», consolidada por la coordinación comercial cada viernes. Archivo original del expediente, sin cambios.

Claves que enlazan con otras bases: `cliente_id`, `sku`

Diccionario de datos (9 columnas):

| Columna | Descripción |
|---|---|
| `cotizacion_id` | Identificador de la cotización (Q###). |
| `fecha` | Fecha de la solicitud (AAAA-MM-DD). |
| `cliente_id` | Cliente que solicita (ver Clientes). |
| `sku` | Referencia cotizada (ver Productos). |
| `cantidad` | Unidades solicitadas. |
| `canal` | Canal por el que se atendió la solicitud. |
| `horas_respuesta` | Horas entre el mensaje del cliente y la primera respuesta del asesor, según lo anota el asesor. |
| `estado` | Ganada o Perdida. |
| `motivo_perdida` | Motivo de la pérdida, completado durante la consolidación semanal. Vacío si se ganó. |

Tabla completa: [COT-01-cotizaciones.md](datos/COT-01-cotizaciones.md)

### VTA-01 · Ventas (`ventas.csv`, 44 filas)

Ventas registradas a partir de cotizaciones ganadas, con valor en pesos colombianos.

**Fuente:** Hoja de ventas, transcrita desde el software contable. Archivo original del expediente, sin cambios.

Claves que enlazan con otras bases: `cotizacion_id`, `cliente_id`, `sku`

Diccionario de datos (7 columnas):

| Columna | Descripción |
|---|---|
| `venta_id` | Identificador de la venta (V###). |
| `cotizacion_id` | Cotización que originó la venta. |
| `fecha` | Fecha de la venta. |
| `cliente_id` | Cliente. |
| `sku` | Referencia vendida. |
| `cantidad` | Unidades. |
| `valor_cop` | Valor total en COP (precio de lista × cantidad, IVA incluido). |

Tabla completa: [VTA-01-ventas.md](datos/VTA-01-ventas.md)

### CLI-01 · Clientes (`clientes.csv`, 12 filas)

Fichas de clientes con segmento, canal preferido y datos de contacto parcialmente enmascarados.

**Fuente:** Columnas 1–4: archivo original del expediente. Columnas 5 en adelante: hoja de clientes y libreta de contactos de los asesores (agregadas en esta versión).

Diccionario de datos (12 columnas):

| Columna | Descripción |
|---|---|
| `cliente_id` | Identificador del cliente (C###). |
| `nombre` | Razón social o nombre. |
| `segmento` | Taller o Particular, según clasificación interna. |
| `canal_preferido` | Canal que el cliente dice preferir. |
| `ciudad` | Municipio. |
| `zona` | Barrio o sector. |
| `fecha_registro` | Fecha de creación de la ficha. |
| `contacto` | Persona de contacto. |
| `telefono` | Teléfono enmascarado (formatos heredados de distintas libretas). |
| `vehiculo_o_especialidad` | Vehículo principal (particulares) o especialidad (talleres). |
| `condicion_pago` | Contado o crédito. |
| `autoriza_tratamiento_datos` | Si consta la autorización de tratamiento de datos personales. |

Tabla completa: [CLI-01-clientes.md](datos/CLI-01-clientes.md)

### PRD-01 · Productos (`productos.csv`, 12 filas)

Catálogo de referencias con precio de lista, marca, compatibilidad, especificación, garantía y proveedor.

**Fuente:** SKU, producto, categoría y precio: catálogo original del expediente (CAT-01). Resto de columnas: fichas de proveedores.

Diccionario de datos (10 columnas):

| Columna | Descripción |
|---|---|
| `sku` | Código interno de la referencia. |
| `producto` | Nombre comercial. |
| `categoria` | Familia del repuesto. |
| `precio_cop` | Precio de lista vigente, IVA incluido. |
| `marca` | Marca del fabricante. |
| `referencia_fabricante` | Código del fabricante. |
| `compatibilidad` | Vehículos compatibles según ficha del proveedor (texto libre). |
| `especificacion` | Datos técnicos principales. |
| `garantia_meses` | Garantía ofrecida. |
| `proveedor` | Proveedor habitual. |

Tabla completa: [PRD-01-productos.md](datos/PRD-01-productos.md)

### INV-01 · Inventario (`inventario.csv`, 12 filas)

Existencias registradas en la hoja frente al conteo físico del 30 de septiembre, con mínimos, tiempos de reposición y unidades vendidas en el trimestre.

**Fuente:** Stock registrado, físico y tiempo de reposición: catálogo original (CAT-01). Mínimos, ubicación, costo y fechas: hoja de inventario y bodega. Unidades vendidas: calculado desde Ventas.

Claves que enlazan con otras bases: `sku`

Diccionario de datos (13 columnas):

| Columna | Descripción |
|---|---|
| `sku` | Referencia. |
| `producto` | Nombre. |
| `categoria` | Familia. |
| `ubicacion` | Estantería en bodega. |
| `stock_registrado` | Unidades según la hoja de inventario. |
| `stock_fisico` | Unidades contadas el 30 de septiembre. |
| `diferencia` | stock_fisico − stock_registrado. |
| `stock_minimo` | Nivel mínimo definido por bodega. |
| `tiempo_reposicion_dias` | Días que tarda el proveedor en entregar. |
| `costo_promedio_cop` | Costo unitario promedio de compra. |
| `ultima_actualizacion_hoja` | Último cambio en la fila de la hoja. |
| `fecha_conteo_fisico` | Fecha del conteo. |
| `unidades_vendidas_jul_sep` | Unidades en Ventas entre julio y septiembre. |

Tabla completa: [INV-01-inventario.md](datos/INV-01-inventario.md)

### INT-01 · Interacciones de atención (`interacciones.csv`, 204 filas)

Contactos entrantes y salientes de julio a septiembre: solicitudes, consultas, estado de pedidos, reclamos y seguimientos, con horas de entrada y tiempos.

**Fuente:** Reconstruido por la coordinación a partir de chats exportados, la hoja de cotizaciones, notas de llamadas y la bandeja de Instagram. Puede estar incompleto.

Claves que enlazan con otras bases: `cliente_id`, `cotizacion_id`, `sku_consultado`, `campana_id`

Diccionario de datos (14 columnas):

| Columna | Descripción |
|---|---|
| `interaccion_id` | Identificador (I####). |
| `fecha` | Fecha del contacto. |
| `hora_entrada` | Hora en que llegó el mensaje o la llamada. |
| `canal` | Canal del contacto. |
| `cliente_id` | Cliente, si fue identificado. Vacío en prospectos. |
| `origen_contacto` | Cómo llegó el cliente, si se registró. |
| `campana_id` | Campaña asociada al origen (ver Campañas). |
| `asesor_id` | Colaborador que atendió (E##). |
| `motivo` | Motivo del contacto. |
| `cotizacion_id` | Cotización relacionada, si existe. |
| `sku_consultado` | Referencia consultada, si se identificó. |
| `minutos_primera_respuesta` | Minutos hasta la primera respuesta. En solicitudes de cotización coincide con horas_respuesta × 60. |
| `minutos_envio_precio` | Minutos desde la entrada hasta que el cliente recibió el precio. Vacío si no consta. |
| `resultado` | Resultado del contacto. |

Tabla completa: [INT-01-interacciones.md](datos/INT-01-interacciones.md)

### MKT-01 · Campañas digitales (`campanas.csv`, 5 filas)

Resultados de las cinco iniciativas de comunicación del trimestre: pauta, contenido orgánico, difusión a talleres y perfil de Google.

**Fuente:** Métricas exportadas de cada plataforma. Contactos, cotizaciones y ventas con origen: cruce con Interacciones, Cotizaciones y Ventas.

Diccionario de datos (18 columnas):

| Columna | Descripción |
|---|---|
| `campana_id` | Identificador (CMP-##). |
| `nombre` | Nombre interno. |
| `canal` | Plataforma. |
| `tipo` | Pauta, orgánico, difusión o perfil local. |
| `fecha_inicio` | Inicio. |
| `fecha_fin` | Fin. |
| `objetivo_declarado` | Objetivo definido al lanzarla. |
| `inversion_cop` | Inversión en pauta. |
| `publicaciones` | Piezas publicadas o envíos. |
| `alcance` | Personas alcanzadas (ver nota de medición). |
| `interacciones` | Reacciones, comentarios, guardados y compartidos (ver nota). |
| `clics` | Clics en enlaces o botones. |
| `mensajes_recibidos_plataforma` | Mensajes directos según la plataforma. |
| `contactos_registrados` | Interacciones de INT-01 con esta campaña como origen. |
| `cotizaciones_con_origen` | Cotizaciones cuyo origen registrado es esta campaña. |
| `ventas_con_origen` | De esas cotizaciones, las ganadas. |
| `valor_ventas_con_origen_cop` | Valor de esas ventas. |
| `nota_medicion` | Aclaraciones sobre cómo se midió. |

Tabla completa: [MKT-01-campanas.md](datos/MKT-01-campanas.md)

### MKT-02 · Publicaciones en redes (`publicaciones.csv`, 22 filas)

Publicaciones de Instagram y Facebook del trimestre con alcance, interacciones, clics y mensajes directos.

**Fuente:** Exportación de estadísticas de Instagram y Facebook.

Claves que enlazan con otras bases: `campana_id`

Diccionario de datos (16 columnas):

| Columna | Descripción |
|---|---|
| `post_id` | Identificador (P##). |
| `fecha` | Fecha de publicación. |
| `red` | Instagram o Facebook. |
| `formato` | Imagen, carrusel, reel o historia. |
| `tema` | Tema principal. |
| `texto` | Texto principal de la pieza. |
| `campana_id` | Campaña a la que pertenece. |
| `pagada` | Si tuvo pauta. |
| `alcance` | Cuentas alcanzadas. |
| `me_gusta` | Reacciones. |
| `comentarios` | Comentarios. |
| `compartidos` | Veces compartida. |
| `guardados` | Veces guardada. |
| `interacciones` | Suma de las cuatro anteriores. |
| `clics_enlace` | Clics en el enlace o botón de contacto. |
| `mensajes_directos` | Mensajes directos atribuidos por la plataforma. |

Tabla completa: [MKT-02-publicaciones.md](datos/MKT-02-publicaciones.md)

### SAC-01 · Peticiones, quejas y reclamos (`pqr.csv`, 10 filas)

Peticiones, quejas, reclamos y garantías registradas en el trimestre, enlazadas con ventas y cotizaciones.

**Fuente:** Hoja de PQR de la coordinación comercial.

Claves que enlazan con otras bases: `cliente_id`, `venta_id`, `cotizacion_id`, `sku`

Diccionario de datos (12 columnas):

| Columna | Descripción |
|---|---|
| `pqr_id` | Identificador (PQR-##). |
| `fecha` | Fecha de registro. |
| `cliente_id` | Cliente. |
| `venta_id` | Venta relacionada, si existe. |
| `cotizacion_id` | Cotización relacionada. |
| `sku` | Referencia. |
| `tipo` | Petición, queja, reclamo o garantía. |
| `canal` | Canal por el que llegó. |
| `descripcion` | Descripción registrada. |
| `estado` | Abierta o cerrada. |
| `dias_resolucion` | Días hasta el cierre. |
| `responsable` | Colaborador responsable (E##). |

Tabla completa: [SAC-01-pqr.md](datos/SAC-01-pqr.md)

## Archivos originales del expediente

Los cuatro CSV entregados en el expediente previo, sin modificaciones. Las bases de este portal los conservan y los amplían: **productos** e **inventario** se separaron del catálogo original, y **clientes** agrega columnas a la derecha.

| Código | Archivo | Nombre | Filas | Markdown |
|---|---|---|---|---|
| CAT-01 | `catalogo_repuestos.csv` | Catálogo de repuestos (original) | 12 | [originales-CAT-01-catalogo_repuestos.md](datos/originales-CAT-01-catalogo_repuestos.md) |
| CLI-01 | `clientes.csv` | Clientes (original, 4 columnas) | 12 | [originales-CLI-01-clientes.md](datos/originales-CLI-01-clientes.md) |
| COT-01 | `cotizaciones.csv` | Cotizaciones (original) | 96 | igual a [COT-01-cotizaciones.md](datos/COT-01-cotizaciones.md) |
| VTA-01 | `ventas.csv` | Ventas (original) | 44 | igual a [VTA-01-ventas.md](datos/VTA-01-ventas.md) |

Estos archivos se regeneran en el navegador con los mismos valores del expediente original. En la versión publicada también están disponibles en la carpeta `data/original` del sitio.

Los registros provienen de distintas hojas y exportaciones consolidadas por el equipo. Pueden contener vacíos, formatos distintos y diferencias entre fuentes; documente cómo los trata en su análisis.

---

*Carsystem Repuestos S.A.S. · Centro de Inteligencia Empresarial · Expediente julio–septiembre 2026. Caso empresarial construido para los Bootcamps Estud-IA con fines educativos. La empresa, las personas, los clientes y los registros son ficticios.*
