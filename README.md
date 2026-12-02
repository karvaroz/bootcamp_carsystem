# bootcamp_carsystem

Material de referencia y planeación para el caso **Carsystem** de los Bootcamps Estud-IA (ESUMER).

Este repositorio **no contiene código**. El MVP del Bootcamp 2 se construye en un repositorio aparte (`carsystem-mesa-aNN`, ver el [plan de implementación](trabajo/bootcamp2/IMPLEMENTATION-PLAN.md)).

La empresa, las personas y los registros del caso son ficticios.

## Estructura

| Carpeta | Contenido | Reglas |
|---|---|---|
| [`fuentes/`](fuentes/) | Material oficial copiado tal cual: portal ESUMER, expediente Carsystem (11 módulos, PDF y bases en Markdown) y guía del Bootcamp 2 | No se edita. Solo se corrigen errores de transcripción. Ver [fuentes/README.md](fuentes/README.md) |
| [`datos/`](datos/) | Los 9 CSV oficiales (`campanas`, `clientes`, `cotizaciones`, `interacciones`, `inventario`, `pqr`, `productos`, `publicaciones`, `ventas`) | Fuente de verdad de los datos. Byte a byte como se descargaron (UTF-8 con BOM, CRLF). Las tablas de `fuentes/expediente-carsystem/datos/` son una copia legible |
| [`trabajo/`](trabajo/) | Trabajo propio: [propuesta detallada](trabajo/propuesta-detallada.md), [requisitos](trabajo/bootcamp2/REQUIREMENTS.md), [plan de implementación](trabajo/bootcamp2/IMPLEMENTATION-PLAN.md) y [juego de diseño T-01](trabajo/bootcamp2/T-01-diseno/README.md) del Bootcamp 2 | Se edita libremente. Cita las fuentes por ruta |
| [`docs/`](docs/) | Análisis del modelo de datos, limpieza, empleados, modelo estrella, seguridad de la base y scripts SQL de Supabase ([`docs/supabase/`](docs/supabase/)) | Se edita libremente. Cita las fuentes por ruta |
