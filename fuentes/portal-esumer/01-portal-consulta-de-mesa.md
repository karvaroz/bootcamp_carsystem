# Portal de participantes · Bootcamps ESUMER

Fuente: https://consultatumesa.netlify.app/ (página única; las vistas cambian con el hash `#inicio`, `#consultar-mesa`, `#informacion`).

Título de la pestaña: **Bootcamps ESUMER · Información y consulta de mesa**
(`Consultar mi mesa · ESUMER` en la vista de búsqueda y `Información del bootcamp · ESUMER` en la vista de material).

Metadatos: idioma `es`, `robots: noindex,nofollow`, `referrer: no-referrer`, color de tema `#1e2b55`. Alojado en Netlify (sitio estático).

## Encabezado

- Logo: **Esumer · Educación Superior · VIGILADA MINEDUCACIÓN**
- Subtítulo: **Habilidades digitales**
- Etiqueta: **Portal de participantes**

## Portada (`#inicio`)

> BOOTCAMPS ESUMER
>
> # Todo lo que necesitas para tu bootcamp
>
> Consulta tu lugar de trabajo y accede al material de información desde un solo sitio.
>
> Etiquetas: `Cinco horarios` · `Consulta individual` · `Información del evento`

Tarjetas:

1. **Consultar mi mesa** (enlace a `#consultar-mesa`)
   Ingresa tu número de cédula y encuentra tu día, horario, equipo, espacio y mesa asignada.
   Acción: *Consultar ubicación →*
2. **Información del bootcamp** (enlace a `#informacion`)
   Revisa el material de consulta, las indicaciones y los recursos preparados para los participantes.
   Acción: *Abrir material →*

Notas rápidas:

- Consulta de mesas y material: disponibles sin conexión a internet.
- El material se abre dentro de este portal.

## Consulta de mesa (`#consultar-mesa`)

> ← Volver al inicio
>
> # Encuentra tu equipo y tu mesa
>
> Solo necesitas tu cédula. Tus datos personales no se muestran en pantalla.

**Consulta de ubicación** — Preinscripciones actualizadas al segundo corte.

Formulario:

- Campo **Número de cédula** (solo números; placeholder *Escribe tu documento*).
- Ayuda: *Escribe únicamente los números de tu documento de identificación.*
- Botones: **Consultar mi mesa** · **Limpiar**
- Estado de carga: *Buscando tu asignación…*
- Aviso de privacidad: *La búsqueda se realiza en este dispositivo. La base integrada no contiene nombres, correos ni números de cédula en texto legible. Los identificadores derivados no equivalen a anonimización absoluta.*

Mensajes posibles:

- Documento inválido (debe tener de 6 a 15 dígitos): *Escribe una cédula válida, utilizando solamente números.*
- Sin resultado: *No encontramos un equipo asignado para esa cédula. Verifica el documento o pregunta al personal logístico.*
- Error del navegador: *No se pudo completar la consulta en este navegador. Utiliza Chrome, Safari o un visor HTML compatible.*

Resultado encontrado (tarjeta):

- Encabezado: *Ubicación encontrada* · **¡Ya sabes dónde participar!** · etiqueta *ESUMER · Bx*
- Fichas: **Días**, **Horario** (inicio – fin), **Bootcamp**, **Equipo**, **Espacio** (destacado), **Mesa** (destacado).
- Si el espacio es *Coworking*: **Atención:** la referencia de la mesa en coworking es provisional. Confirma su ubicación con el personal logístico al llegar.
- **Ubica tu espacio**: mini mapa con las áreas **A**, **C**, **B** y **Coworking**; leyenda *A arriba, C debajo, B a la izquierda y coworking a la derecha.*

### Horarios de los cinco bootcamps

| Bootcamp | Días | Inicio | Fin | Participantes asignados | Equipos |
|---|---|---|---|---|---|
| B1 | Martes y jueves | 2:00 p. m. | 5:00 p. m. | 154 | 26 |
| B2 | Martes y jueves | 6:30 p. m. | 9:30 p. m. | 155 | 26 |
| B3 | Miércoles y viernes | 6:30 p. m. | 9:30 p. m. | 155 | 26 |
| B4 | Sábado | 9:00 a. m. | 4:00 p. m. | 251 | 42 |
| B5 | Domingo | 9:00 a. m. | 4:00 p. m. | 117 | 20 |

### Cómo funciona la búsqueda (lógica del sitio)

1. Se limpia el documento dejando solo dígitos y se exige entre 6 y 15 dígitos.
2. Se calcula `h = SHA-256(salt + ":" + cédula)` y luego se vuelve a aplicar SHA-256 **6999** veces más (`rounds = 7000`), con la sal `b1df594a5d22260110b1a606cca1fa64`.
3. El hash resultante se busca en la tabla `consulta` embebida en la página (`<script id="lookup-db" type="application/json">`, versión 2). Cada entrada devuelve `[bootcamp, equipo, espacio, mesa]`.
4. Todo ocurre en el navegador, sin llamadas a un servidor.

### Estructura de la base `lookup-db`

- Entradas (participantes): **832** (el pie de página dice *Consulta del segundo corte · 832 participantes*).
- Asignaciones distintas (equipo/mesa): **140**.
- Participantes por equipo: mínimo 5, máximo 6.

Distribución por bootcamp y espacio:

| Bootcamp | Espacio | Equipos | Participantes |
|---|---|---|---|
| B1 | A | 18 | 106 |
| B1 | B | 8 | 48 |
| B2 | A | 18 | 108 |
| B2 | B | 8 | 47 |
| B3 | A | 18 | 108 |
| B3 | B | 8 | 47 |
| B4 | A | 18 | 108 |
| B4 | B | 12 | 71 |
| B4 | C | 6 | 36 |
| B4 | Coworking | 6 | 36 |
| B5 | A | 18 | 105 |
| B5 | B | 2 | 12 |

Equipos y mesas (todas las asignaciones existentes):

| Bootcamp | Equipo | Espacio | Mesa | Participantes |
|---|---|---|---|---|
| B1 | B1-01 | A | A-01 | 6 |
| B1 | B1-02 | A | A-02 | 6 |
| B1 | B1-03 | A | A-03 | 6 |
| B1 | B1-04 | A | A-04 | 6 |
| B1 | B1-05 | A | A-05 | 6 |
| B1 | B1-06 | A | A-06 | 6 |
| B1 | B1-07 | A | A-07 | 6 |
| B1 | B1-08 | A | A-08 | 6 |
| B1 | B1-09 | A | A-09 | 5 |
| B1 | B1-10 | A | A-10 | 6 |
| B1 | B1-11 | A | A-11 | 6 |
| B1 | B1-12 | A | A-12 | 6 |
| B1 | B1-13 | A | A-13 | 6 |
| B1 | B1-14 | A | A-14 | 6 |
| B1 | B1-15 | A | A-15 | 6 |
| B1 | B1-16 | A | A-16 | 6 |
| B1 | B1-17 | A | A-17 | 6 |
| B1 | B1-18 | A | A-18 | 5 |
| B1 | B1-19 | B | B-01 | 6 |
| B1 | B1-20 | B | B-02 | 6 |
| B1 | B1-21 | B | B-03 | 6 |
| B1 | B1-22 | B | B-04 | 6 |
| B1 | B1-23 | B | B-05 | 6 |
| B1 | B1-24 | B | B-06 | 6 |
| B1 | B1-25 | B | B-07 | 6 |
| B1 | B1-26 | B | B-08 | 6 |
| B2 | B2-01 | A | A-01 | 6 |
| B2 | B2-02 | A | A-02 | 6 |
| B2 | B2-03 | A | A-03 | 6 |
| B2 | B2-04 | A | A-04 | 6 |
| B2 | B2-05 | A | A-05 | 6 |
| B2 | B2-06 | A | A-06 | 6 |
| B2 | B2-07 | A | A-07 | 6 |
| B2 | B2-08 | A | A-08 | 6 |
| B2 | B2-09 | A | A-09 | 6 |
| B2 | B2-10 | A | A-10 | 6 |
| B2 | B2-11 | A | A-11 | 6 |
| B2 | B2-12 | A | A-12 | 6 |
| B2 | B2-13 | A | A-13 | 6 |
| B2 | B2-14 | A | A-14 | 6 |
| B2 | B2-15 | A | A-15 | 6 |
| B2 | B2-16 | A | A-16 | 6 |
| B2 | B2-17 | A | A-17 | 6 |
| B2 | B2-18 | A | A-18 | 6 |
| B2 | B2-19 | B | B-01 | 5 |
| B2 | B2-20 | B | B-02 | 6 |
| B2 | B2-21 | B | B-03 | 6 |
| B2 | B2-22 | B | B-04 | 6 |
| B2 | B2-23 | B | B-05 | 6 |
| B2 | B2-24 | B | B-06 | 6 |
| B2 | B2-25 | B | B-07 | 6 |
| B2 | B2-26 | B | B-08 | 6 |
| B3 | B3-01 | A | A-01 | 6 |
| B3 | B3-02 | A | A-02 | 6 |
| B3 | B3-03 | A | A-03 | 6 |
| B3 | B3-04 | A | A-04 | 6 |
| B3 | B3-05 | A | A-05 | 6 |
| B3 | B3-06 | A | A-06 | 6 |
| B3 | B3-07 | A | A-07 | 6 |
| B3 | B3-08 | A | A-08 | 6 |
| B3 | B3-09 | A | A-09 | 6 |
| B3 | B3-10 | A | A-10 | 6 |
| B3 | B3-11 | A | A-11 | 6 |
| B3 | B3-12 | A | A-12 | 6 |
| B3 | B3-13 | A | A-13 | 6 |
| B3 | B3-14 | A | A-14 | 6 |
| B3 | B3-15 | A | A-15 | 6 |
| B3 | B3-16 | A | A-16 | 6 |
| B3 | B3-17 | A | A-17 | 6 |
| B3 | B3-18 | A | A-18 | 6 |
| B3 | B3-19 | B | B-01 | 6 |
| B3 | B3-20 | B | B-02 | 5 |
| B3 | B3-21 | B | B-03 | 6 |
| B3 | B3-22 | B | B-04 | 6 |
| B3 | B3-23 | B | B-05 | 6 |
| B3 | B3-24 | B | B-06 | 6 |
| B3 | B3-25 | B | B-07 | 6 |
| B3 | B3-26 | B | B-08 | 6 |
| B4 | B4-01 | A | A-01 | 6 |
| B4 | B4-02 | A | A-02 | 6 |
| B4 | B4-03 | A | A-03 | 6 |
| B4 | B4-04 | A | A-04 | 6 |
| B4 | B4-05 | A | A-05 | 6 |
| B4 | B4-06 | A | A-06 | 6 |
| B4 | B4-07 | A | A-07 | 6 |
| B4 | B4-08 | A | A-08 | 6 |
| B4 | B4-09 | A | A-09 | 6 |
| B4 | B4-10 | A | A-10 | 6 |
| B4 | B4-11 | A | A-11 | 6 |
| B4 | B4-12 | A | A-12 | 6 |
| B4 | B4-13 | A | A-13 | 6 |
| B4 | B4-14 | A | A-14 | 6 |
| B4 | B4-15 | A | A-15 | 6 |
| B4 | B4-16 | A | A-16 | 6 |
| B4 | B4-17 | A | A-17 | 6 |
| B4 | B4-18 | A | A-18 | 6 |
| B4 | B4-19 | B | B-01 | 6 |
| B4 | B4-20 | B | B-02 | 6 |
| B4 | B4-21 | B | B-03 | 6 |
| B4 | B4-22 | B | B-04 | 6 |
| B4 | B4-23 | B | B-05 | 6 |
| B4 | B4-24 | B | B-06 | 6 |
| B4 | B4-25 | B | B-07 | 6 |
| B4 | B4-26 | B | B-08 | 6 |
| B4 | B4-27 | B | B-09 | 6 |
| B4 | B4-28 | B | B-10 | 6 |
| B4 | B4-29 | B | B-11 | 5 |
| B4 | B4-30 | B | B-12 | 6 |
| B4 | B4-31 | C | C-01 | 6 |
| B4 | B4-32 | C | C-02 | 6 |
| B4 | B4-33 | C | C-03 | 6 |
| B4 | B4-34 | C | C-04 | 6 |
| B4 | B4-35 | C | C-05 | 6 |
| B4 | B4-36 | C | C-06 | 6 |
| B4 | B4-37 | Coworking | CW-01 | 6 |
| B4 | B4-38 | Coworking | CW-02 | 6 |
| B4 | B4-39 | Coworking | CW-03 | 6 |
| B4 | B4-40 | Coworking | CW-04 | 6 |
| B4 | B4-41 | Coworking | CW-05 | 6 |
| B4 | B4-42 | Coworking | CW-06 | 6 |
| B5 | B5-01 | A | A-01 | 6 |
| B5 | B5-02 | A | A-02 | 6 |
| B5 | B5-03 | A | A-03 | 6 |
| B5 | B5-04 | A | A-04 | 6 |
| B5 | B5-05 | A | A-05 | 6 |
| B5 | B5-06 | A | A-06 | 6 |
| B5 | B5-07 | A | A-07 | 5 |
| B5 | B5-08 | A | A-08 | 6 |
| B5 | B5-09 | A | A-09 | 6 |
| B5 | B5-10 | A | A-10 | 6 |
| B5 | B5-11 | A | A-11 | 6 |
| B5 | B5-12 | A | A-12 | 6 |
| B5 | B5-13 | A | A-13 | 5 |
| B5 | B5-14 | A | A-14 | 6 |
| B5 | B5-15 | A | A-15 | 6 |
| B5 | B5-16 | A | A-16 | 6 |
| B5 | B5-17 | A | A-17 | 5 |
| B5 | B5-18 | A | A-18 | 6 |
| B5 | B5-19 | B | B-01 | 6 |
| B5 | B5-20 | B | B-02 | 6 |

## Información del bootcamp (`#informacion`)

Barra superior:

- ← Volver al inicio
- **Material del bootcamp** · Carsystem · Centro de Inteligencia
- *Disponible sin internet*

Mientras carga: *Preparando el material interactivo…* (si falla: *No se pudo cargar el material en este navegador. Prueba con Chrome, Edge o Safari.*).

El material es una aplicación independiente (`Carsystem · Centro de Inteligencia`, descripción: *Expediente empresarial interactivo de Carsystem para los Bootcamps Estud-IA*) incrustada en un iframe con `sandbox="allow-scripts allow-forms allow-downloads allow-modals"`. Su contenido completo está en la carpeta [expediente-carsystem/](../expediente-carsystem/).

## Pie de página

**ESUMER** · Bootcamps Habilidades Digitales — Consulta del segundo corte · 832 participantes
