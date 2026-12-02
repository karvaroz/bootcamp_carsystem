# Scraping de consultatumesa.netlify.app

Copia en Markdown de todo el contenido del sitio **https://consultatumesa.netlify.app/** capturado el 3 de noviembre de 2026.

El sitio es una página única (SPA) con dos partes:

1. **Portal de participantes de los Bootcamps ESUMER** (consulta de mesa). Ver [01-portal-consulta-de-mesa.md](portal-esumer/01-portal-consulta-de-mesa.md).
2. **Material del bootcamp: "Carsystem · Centro de Inteligencia"**, una aplicación React embebida (en base64) dentro de la misma página y abierta en un iframe desde `#informacion`. Es un expediente empresarial interactivo con diez módulos. Ver la carpeta [expediente-carsystem/](expediente-carsystem/).

## Contenido

| Archivo | Contenido |
|---|---|
| [01-portal-consulta-de-mesa.md](portal-esumer/01-portal-consulta-de-mesa.md) | Portada, buscador de mesa, horarios, estructura de la base de consulta |
| [expediente-carsystem/00-inicio-y-recorrido.md](expediente-carsystem/00-inicio-y-recorrido.md) | Página de inicio del expediente, cifras, recorrido guiado (15 pasos), cuaderno |
| [expediente-carsystem/01-nuestra-empresa.md](expediente-carsystem/01-nuestra-empresa.md) | Historia, propósito, portafolio, segmentos, propuesta comercial, metas, equipo y testimonios (TES-01…TES-09) |
| [expediente-carsystem/02-sala-de-gerencia.md](expediente-carsystem/02-sala-de-gerencia.md) | Comunicado GER-01, objetivos estratégicos, preocupaciones, prioridades, restricciones GER-02, expectativas, preguntas del comité |
| [expediente-carsystem/03-operacion-comercial.md](expediente-carsystem/03-operacion-comercial.md) | Proceso comercial en nueve etapas (OPE-01) con registros, observaciones, evidencias, preguntas y datos de cada etapa |
| [expediente-carsystem/04-clientes-y-conversaciones.md](expediente-carsystem/04-clientes-y-conversaciones.md) | 12 perfiles de clientes con su detalle, 9 conversaciones (AT), 3 correos (EM), 10 PQR, 6 reseñas (RES), frecuentes y no concretados |
| [expediente-carsystem/05-inventario-y-catalogo.md](expediente-carsystem/05-inventario-y-catalogo.md) | 12 referencias con ficha técnica, compatibilidad, precio, existencias y movimiento comercial |
| [expediente-carsystem/06-inteligencia-comercial.md](expediente-carsystem/06-inteligencia-comercial.md) | Tablero de indicadores, descripción y diccionario de las 9 bases, relaciones entre tablas, archivos originales |
| [expediente-carsystem/07-marketing-y-comunicaciones.md](expediente-carsystem/07-marketing-y-comunicaciones.md) | Canales digitales, 22 publicaciones con comentarios, 5 campañas, 6 mensajes comerciales (DOC-COM), catálogo de contenidos |
| [expediente-carsystem/08-tecnologia-e-infraestructura.md](expediente-carsystem/08-tecnologia-e-infraestructura.md) | Diagnóstico TEC-01…TEC-04, arquitectura, herramientas, equipos, conectividad, respaldos, accesos, integración, seguridad, incidentes INC-01…INC-05 |
| [expediente-carsystem/09-mision-y-poster.md](expediente-carsystem/09-mision-y-poster.md) | Reto, disciplinas, reglas, agenda, secciones del póster, criterios de jurados, lista de verificación |
| [expediente-carsystem/10-indice-de-evidencias.md](expediente-carsystem/10-indice-de-evidencias.md) | Índice de las 65 evidencias codificadas y sus relaciones |
| [expediente-carsystem/datos/](expediente-carsystem/datos/) | Las 9 bases de datos completas en tablas Markdown (COT-01, VTA-01, CLI-01, PRD-01, INV-01, INT-01, MKT-01, MKT-02, SAC-01) y 2 de los 4 archivos originales: CAT-01 ([catálogo de repuestos](expediente-carsystem/datos/originales-CAT-01-catalogo_repuestos.md)) y CLI-01 ([clientes, 4 columnas](expediente-carsystem/datos/originales-CLI-01-clientes.md)). Los otros dos, COT-01 y VTA-01, son iguales a las bases actuales y no tienen archivo aparte (ver [06-inteligencia-comercial.md](expediente-carsystem/06-inteligencia-comercial.md#archivos-originales-del-expediente)) |

## Otras fuentes de esta carpeta

Estas no vienen del scraping del sitio.

| Archivo | Contenido |
|---|---|
| [expediente-carsystem/Carsystem_Centro_de_Inteligencia.pdf](expediente-carsystem/Carsystem_Centro_de_Inteligencia.pdf) | PDF oficial de la portada del expediente (cifras, horario, rutas de entrega, cobertura) |
| [bootcamp2-guia/](bootcamp2-guia/) | Guía del Bootcamp 2 (nivel alto): fotos de las cinco páginas (`1–5.jpeg`) y su transcripción (`1–5.md`) |
| [../datos/](../datos/) | Los 9 CSV oficiales, sin modificar (UTF-8 con BOM, CRLF) |

## Método

- El HTML de la portada se descargó con `curl`. Los textos visibles se copiaron tal cual.
- El material Carsystem viene embebido como `<script id="carsystem-bundle" type="application/octet-stream">` (HTML en base64, ~647 KB) que la página decodifica y carga en un iframe. Se decodificó y se renderizó en un navegador para copiar los textos de cada módulo, pestaña, etapa, ficha y ventana emergente.
- Las bases de datos y los textos estructurados (conversaciones, testimonios, incidentes, etc.) se extrajeron directamente de los literales JavaScript del bundle, sin modificar valores, y se volcaron como tablas Markdown. Los indicadores derivados (totales, porcentajes) se recalcularon y coinciden con los que muestra el portal.
- Los gráficos (barras por mes, histogramas, diagrama de arquitectura) no tienen texto; se describen o se reemplazan por los valores que los alimentan.
- La base de consulta de mesa del portal ESUMER está cifrada con hashes (SHA-256 iterado con sal); no contiene cédulas ni nombres en texto legible, por lo que solo se documenta su estructura y la distribución de asignaciones.
