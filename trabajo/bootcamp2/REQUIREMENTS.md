# Requisitos — Bootcamp 2 Carsystem 360, Nivel alto (MVP)

Extraídos de las cinco transcripciones de esta carpeta (`1.md` … `5.md`). Cada sección corresponde a un archivo.
Tipos: **F** funcional · **NF** no funcional · **SEC** seguridad · **NEG** negocio · **ENT** entrega · **KPI** indicador.

---

## Stack tecnológico mencionado

| Capa | Tecnología | Uso indicado | Fuente |
|---|---|---|---|
| Backend / API | **Python + FastAPI** (o **Node.js + Express**) | API y frontend en un solo proceso; reglas, seguridad, auditoría | 2.md |
| Frontend | Interfaz servida por la propia API | Ninguna pantalla toca la base | 1.md, 2.md |
| Base de datos | **SQLite** (`carsystem.db`) | Referencias, cotizaciones, histórico, usuarios; carga inicial desde CSV | 2.md |
| IA | **Gemini (API de Gemini)** | Clasifica urgencia y redacta borrador; base de conocimiento; precisión sobre PQR | 1.md, 2.md, 3.md |
| Automatización | **Make** (webhooks, escenarios) | Correos, avisos, seguimiento al cliente, alerta de ROAS | 2.md, 3.md, 4.md |
| Analítica | **Power BI Desktop** (`.pbix`) + **Conector Web de Power Query** | Línea base y KPI con meta, sobre un endpoint de solo lectura | 2.md, 5.md |
| Arranque | `iniciar.bat` / `iniciar.sh` | Instala, crea la base, carga CSV y levanta la API | 2.md |
| Control de versiones | **GitHub** | Repositorio `carsystem-mesa-aNN` | 4.md, 5.md |
| Diseño | **Canva** (o **Figma**) | Piezas, diagramas y plantillas hechas a mano | 3.md |
| Entorno | Portátil **Windows** de la mesa | Python y Power BI Desktop instalados | 5.md |
| Publicación (a elección) | Local, Lovable, Vercel, Netlify, Render, Railway, AWS (capa gratuita / Academy Learner Lab), Oracle (OCI Always Free) u otra | URL pública con HTTPS o arranque local | 2.md, 5.md |
| Secretos | Archivo `.env` / variables de entorno | Claves fuera del repositorio | 2.md, 3.md |

**Fuera de alcance (no construir):** contenedores, integración continua, balanceadores, dominio propio, microservicios, reserva de inventario, chatbots, comercio electrónico en plataformas, video. *(2.md)*

---

## 1.md — El reto y qué se construye

### Contexto
- Mediana de **4 h** para dar precio; se pierden 52 de 96 cotizaciones (cierre 45,8 %, COT-01); inventario registrado ≠ físico (284 vs 127, INV-01); muchas ventas sin canal.
- Objetivo único: **reducir el tiempo de respuesta en la venta**.

| ID | Tipo | Requisito |
|---|---|---|
| R1-01 | NF | Mesa con al menos dos integrantes que programan; MVP construido en **6 horas**. |
| R1-02 | NF | Incluye base de datos relacional propia, API propia, automatización con IA, analítica, seguridad y relacionamiento con el cliente. |
| R1-03 | NF | La API concentra reglas y seguridad; **ninguna pantalla accede directamente a la base**. |
| R1-04 | NF | Arranque con **un solo comando** siguiendo el README. |
| R1-05 | F | **(1) Catálogo** por marca, línea y año con las **12 referencias**, precio y existencias (INV-01). |
| R1-06 | F | **(2) Solicitud** con nombre, tipo de cliente, canal y autorización según **Ley 1581** (protección de datos). |
| R1-07 | F | **(3) Respuesta automática:** con existencias, la API calcula precio y vigencia, registra la hora y envía el correo en segundos. |
| R1-08 | F | **(4) Bandeja del asesor:** sin existencias, Gemini da urgencia y borrador; el asesor confirma. |
| R1-09 | F | **(5) Cierre** con motivo obligatorio, que descuenta existencias. |
| R1-10 | F | **(6) Tablero** con línea base y metas. |
| R1-11 | SEC | **(7) Seguridad y ejecución:** ocho controles, un solo comando y despliegue documentado. |
| R1-12 | NEG | **(8) Relacionamiento** (ver 3.md, sección 5). |
| R1-13 | NF | El uso de IA (incluido código) se permite solo si se **declara y documenta**. |
| R1-14 | ENT | El jurado califica lo entregado hasta el **12 de diciembre de 2026**. |

---

## 2.md — Arquitectura, ejecución, publicación e indicadores

### Arquitectura
Clientes (talleres y particulares) y Equipo Carsystem (asesor y gerencia, con login) → navegador → **API + frontend (un proceso)** → SQL parametrizado → **SQLite**. La API llama a Gemini y Make, y expone un endpoint de solo lectura para Power BI. Todo corre en el portátil de la mesa con el script de arranque.

| ID | Tipo | Requisito |
|---|---|---|
| R2-01 | NF | API y frontend en un solo proceso (FastAPI o Express). |
| R2-02 | SEC | Login con roles y contraseñas con hash; validación de entradas. |
| R2-03 | F | La API realiza respuesta automática, auditoría y llamada a Gemini. |
| R2-04 | SEC | Claves solo en `.env`, fuera del repositorio. |
| R2-05 | SEC | Acceso a la base solo con **SQL parametrizado**; solo la API abre `carsystem.db`. |
| R2-06 | F | La base guarda referencias, cotizaciones, histórico y usuarios. |
| R2-07 | F | Los CSV del expediente se cargan automáticamente en el primer arranque. |
| R2-08 | NF | Respaldo de la base copiando el archivo. |
| R2-09 | F | Gemini clasifica la urgencia y redacta el borrador. |
| R2-10 | F | Make envía correos, avisos y seguimiento al cliente. |
| R2-11 | F | Power BI muestra línea base y KPI con meta mediante el conector Web sobre un endpoint de solo lectura. |
| R2-12 | NF | `iniciar.bat` / `iniciar.sh` instala dependencias, crea la base, carga los CSV y levanta la API. |
| R2-13 | ENT | Lugar de publicación a elección; el jurado debe poder usarlo hasta el 12/12 por URL pública **HTTPS** o con un solo comando en local. |
| R2-14 | NF | Ningún pago es obligatorio. |
| R2-15 | SEC | La API, las claves y la base **nunca** van en el navegador ni en un sitio estático. |
| R2-16 | ENT | `docs/despliegue.md`: dónde quedó, por qué se eligió, cómo se entra y qué controles se activaron. |

### Indicadores (sección 3; termina en 3.md)
Nueve indicadores, cada uno frente a su línea base y su meta.

| ID | Indicador | Línea base → Meta |
|---|---|---|
| KPI-01 | Tiempo de respuesta (mediana con MEDIAN) | 4 h → menor |
| KPI-02 | Respuestas automáticas | 0 % → la mesa define |
| KPI-03 | Tasa de cierre | 45,8 % → igual o mayor |
| KPI-04 | Cotizaciones con canal | histórico → 100 % |
| KPI-05 | Recuperadas tras recordatorio | sin registro → *(meta no indicada por separado)* |
| KPI-06 | Venta cruzada | sin registro → E-Commerce |
| KPI-07 | Conversión por segmento | histórico → la mesa define |
| KPI-08 | ROAS por campaña | expediente → Marketing |
| KPI-09 | Conversión por versión A/B del recordatorio | gana la que convierte mejor |

---

## 3.md — Seguridad y gobierno de datos; frente de negocio

### Ocho controles con evidencia (el jurado verifica dos)
| ID | Requisito |
|---|---|
| SEC-01 | Autenticación con hash. |
| SEC-02 | Rol verificado en la API; **solo gerencia cambia precios**. |
| SEC-03 | Validación de entradas y consultas parametrizadas. |
| SEC-04 | Claves en variables de entorno. |
| SEC-05 | Solo datos del caso (minimización). |
| SEC-06 | Auditoría: usuario y hora de cada cambio. |
| SEC-07 | Respaldo y restauración de SQLite. |
| SEC-08 | Clave de Gemini solo en la API; el asesor confirma lo que propone la IA. |

### Al publicar y gobierno de datos
| ID | Requisito |
|---|---|
| SEC-09 | Solo HTTPS; base sin exponer; claves nunca en el bucket ni en el navegador. |
| SEC-10 | Usuarios de prueba sin contraseñas por defecto; verificación en dos pasos y alerta de presupuesto. |
| SEC-11 | Seguimiento con autorización separada, opción de baja y máximo dos mensajes. |
| SEC-12 | A Gemini solo se envían datos del expediente. |
| SEC-13 | La cartera RFM solo la ve gerencia. |
| SEC-14 | Tras la calificación se retira la publicación y se revocan las claves. |

### Frente de negocio (sección 5)
Recorrido por segmento: **taller** (recurrente, a crédito) y **particular** (una compra). Las piezas las usa el MVP en funcionamiento.

| ID | Disciplina | Requisito |
|---|---|---|
| NEG-01 | Marketing | Atribución con enlace y código de campaña (`?c=WA-CMP01` y uno propio para el lanzamiento). |
| NEG-02 | Marketing | Panel con costo por venta, ROAS y embudo; escenario de Make. |
| NEG-03 | Marketing (reto) | Costo máximo por venta; escenario con 20 % menos de inversión; alerta en Make cuando el ROAS cae bajo el umbral. |
| NEG-04 | Marketing (mínimo) | Tres campañas con ROAS y el escenario. |
| NEG-05 | Contenidos | Base de conocimiento en la base de datos. |
| NEG-06 | Contenidos | Instrucciones de Gemini versionadas con ocho casos; A/B del recordatorio. |
| NEG-07 | Contenidos | Lanzamiento de la nueva imagen: concepto, mensaje y tres piezas (publicación, historia, correo). |
| NEG-08 | Contenidos | Plantillas del front: guía de estilo y diseño de pantallas que implementa el frente de interfaz. |
| NEG-09 | Contenidos (reto) | Precisión de la IA sobre 10 PQR y tres ataques resistidos. |
| NEG-10 | Contenidos (mínimo) | Doce preguntas, tres piezas, tres pantallas, A/B y precisión medidas. |
| NEG-11 | E-Commerce | Cartera RFM, regla por segmento que aplica la API y valor por segmento. |
| NEG-12 | E-Commerce | Oferta de inauguración con vigencia como regla de la API. |
| NEG-13 | E-Commerce | Diagramas del recorrido del cliente y del embudo; plantilla de tarjeta de producto. |
| NEG-14 | E-Commerce (reto) | Margen mínimo en toda regla y oferta; cinco pruebas de precio que la API pasa; punto de reorden (INV-01). |
| NEG-15 | E-Commerce (mínimo) | Tres segmentos, oferta, dos diagramas y las pruebas en verde. |
| NEG-16 | Todas | Piezas hechas a mano en Canva/Figma, con fotos propias o de bancos libres, **sin imágenes generadas por IA**; la IA solo apoya ideas o textos y se declara. |
| NEG-17 | Todas | Enlaces de visualización en `docs/negocio.md`. |
| NEG-18 | Integración | Cuatro integraciones técnicas: cargar sus CSV, guardar el código de campaña, pasar pregunta y regla, convertir los casos de precio en pruebas. |

---

## 4.md — Informe de negocio, entrega y evaluación

| ID | Tipo | Requisito |
|---|---|---|
| R4-01 | ENT | **Informe de negocio** (`docs/negocio.md`, 2 páginas): resultado de los cinco criterios de aceptación, lectura del tablero, precisión y ataques de la IA, y recomendación firmada por cada disciplina. |
| R4-02 | F | **Seguimiento:** la API avisa al webhook de Make; para la prueba del jurado el plazo baja a **2 minutos**. |
| R4-03 | ENT | MVP funcionando (URL pública o arranque local con un comando) hasta el 12/12. |
| R4-04 | ENT | Repositorio GitHub con el nombre de la mesa (ej. `carsystem-mesa-a03`). |
| R4-05 | ENT | README con instrucciones de prueba; scripts. |
| R4-06 | ENT | Carpeta `docs/` con `.pbix`, evidencias, aportes, nota de IA, `despliegue.md` y `negocio.md`. |
| R4-07 | ENT | `integrantes.txt` en la raíz: integrantes y URL del MVP, la API y el repositorio. |
| R4-08 | SEC | Un usuario de prueba por rol, entregado en el formulario docente, **nunca en el repositorio**. |
| R4-09 | NF | El MVP debe superar una **prueba no anunciada** del jurado. |
| R4-10 | NF | La tabla de aportes debe coincidir con los commits. |
| R4-11 | NF | Si el MVP no es viable, el equipo puede pasar al nivel intermedio; lo que no funcione se califica tal como está. |

### Rúbrica
| Criterio | Peso | Descriptor de logro |
|---|---|---|
| El flujo funciona | 25 % | Las seis etapas funcionan sobre la API y la base; se supera la prueba no anunciada |
| Tablero e indicadores | 15 % | Línea base e indicadores con meta; el tiempo cambia al actualizar |
| Seguridad y nube | 15 % | Ocho controles con evidencia, dos verificados; despliegue documentado y accesible; claves fuera del código |
| Frente de negocio | 15 % | Piezas funcionando, retos resueltos; informe con recomendación firmada |
| Aportes y trabajo en equipo | 15 % | La tabla de aportes muestra quién hizo qué, visible en commits o en el MVP |
| Uso responsable de la IA | 10 % | Tres ejemplos declarados y corregidos; la IA no fija precios y resiste la manipulación |
| Ejecución reproducible | 5 % | Un solo comando con el README desde una copia limpia *(5.md)* |

---

## 5.md — Agenda, hitos y referencias

| ID | Tipo | Requisito |
|---|---|---|
| R5-01 | NF | Ejecución reproducible: un solo comando con el README **desde una copia limpia**. |
| R5-02 | NF | Entorno: Python y Power BI Desktop en el portátil Windows. |
| R5-03 | F | Endpoints de **búsqueda** y **cotización**. |
| R5-04 | F | Power BI con página de **línea base** y página de **operación** (tiempo de respuesta, cierre y canal frente a línea base y meta). |
| R5-05 | SEC | Commit sin claves. |
| R5-06 | F | Sin existencias, la API llama a Gemini y avisa al asesor por Make. |

### Hitos de aceptación
| Hito | Criterio |
|---|---|
| H1 (1:00) | El script de arranque levanta la API con las 12 referencias |
| H2 (2:00) | Una cotización con existencias recibe precio automático en segundos |
| H3 (3:00) | El flujo completo funciona por las dos ramas (con y sin existencias) |
| H4 (4:30) | El tiempo de respuesta cambia en Power BI al actualizar tras una cotización |

### Referencias citadas
OCI Always Free · OCI FAQ · AWS capa gratuita · AWS Academy Learner Lab · Render (servicios gratuitos) · Webhooks Make · API de Gemini · Conector Web de Power Query · Nivel intermedio («Bootcamp 2 – Versión intermedia») · evaluaciones del bootcamp 1.

---

## Referencias técnicas: qué aporta cada una a los requisitos

Consultado el **2026-12-01** en las páginas oficiales (y foros donde se indica). Los planes gratuitos cambian con frecuencia: confirmar cifras en la página oficial antes de decidir.

### API de Gemini — R1-08, R2-09, SEC-08, SEC-12, NEG-06, NEG-09
- **Qué aporta:** clasificar la urgencia y redactar el borrador para el asesor; base de conocimiento y pruebas de precisión sobre PQR.
- **Plan gratuito:** las cuentas nuevas empiezan en el Free Tier, con acceso a ciertos modelos hasta sus límites gratuitos. Los límites (peticiones por minuto, tokens por minuto, peticiones por día) varían por modelo y se aplican **por proyecto, no por clave**; el cupo diario se reinicia a medianoche hora del Pacífico. Ver los límites del modelo elegido en AI Studio.
- **Impacto en los requisitos:**
  - En el Free Tier, los prompts y respuestas **pueden usarse para mejorar los productos de Google** (en el plan de pago no). Esto refuerza SEC-05 y SEC-12: a Gemini solo datos del expediente, nunca datos personales reales de clientes (Ley 1581).
  - La clave va solo en la API (SEC-08, R2-04). Si se agota el cupo, la rama sin existencias debe seguir funcionando: el asesor puede responder sin borrador de IA.
- Fuentes: [Precios](https://ai.google.dev/pricing) · [Límites de uso](https://ai.google.dev/gemini-api/docs/rate-limits)

### Webhooks de Make — R2-10, R4-02, R5-06, NEG-02, NEG-03
- **Qué aporta:** la API llama a un *Custom Webhook* de Make, que envía el correo de respuesta, el aviso al asesor, el seguimiento y la alerta de ROAS.
- **Plan gratuito:** incluye webhooks; unos **1.000 créditos al mes** y **2 escenarios activos**. Cada webhook recibido consume al menos 1 crédito, más 1 por módulo posterior. Sin créditos, los escenarios se detienen. Los registros del webhook se guardan 3 días.
- **Impacto en los requisitos:**
  - Con solo 2 escenarios activos no cabe un escenario por flujo (respuesta, aviso, seguimiento, alerta ROAS). Usar **un webhook con un router** que bifurque según un campo `tipo` del JSON que envía la API.
  - Presupuestar créditos para las pruebas del jurado (seguimiento a 2 minutos, R4-02).
- Fuentes: [Precios de Make](https://www.make.com/en/pricing) · [Parámetros de precio](https://make.com/en/help/general/pricing-parameters) · [Webhooks (Gateway)](https://www.make.com/en/help/app/gateway) · [Foro: webhooks en el plan Free](https://community.make.com/t/does-the-free-plan-include-the-use-of-webhooks/103223)

### Conector Web de Power Query (Power BI Desktop) — R2-11, R5-04, H4
- **Qué aporta:** leer el endpoint de solo lectura de la API (JSON) desde Power BI Desktop para las páginas de línea base y de operación.
- **Cómo:** `Web.Contents` admite autenticación Anonymous, Windows, Basic, Web API, cuenta organizacional y Service Principal. Para un endpoint JSON se usa la opción de **API web** (`Json.Document(Web.Contents(...))`); la opción de *página web* usa un control de navegador y requiere gateway.
- **Impacto en los requisitos:**
  - El `.pbix` va en `docs/` (R4-06). Si la consulta lleva una clave en un encabezado, **la clave quedaría dentro del `.pbix` en el repositorio**, lo que choca con R2-04 y R5-05. Opciones: un endpoint de solo lectura sin datos personales y sin clave, o un token de solo lectura que se revoque tras la calificación (SEC-14).
  - El hito H4 (el tiempo cambia al actualizar) se cumple con **Actualizar** en Desktop; no hace falta publicar en el servicio de Power BI. Los foros reportan fallos de actualización en el servicio con claves en encabezados.
- Fuentes: [Conector Web (Microsoft Learn)](https://learn.microsoft.com/power-query/connectors/web/web) · [Foro: acceso anónimo](https://community.fabric.microsoft.com/t5/Service/Anonymous-access/m-p/277234)

### OCI Always Free y OCI FAQ — R2-13, SEC-09, SEC-10
- **Qué aporta:** un servidor gratuito permanente para publicar la API con URL pública.
- **Recursos Always Free:** Ampere A1 (equivalente a **4 OCPU y 24 GB de RAM** al mes, repartibles en hasta 4 VM), 2 VM AMD, 2 Autonomous Database, **200 GB** de almacenamiento en bloque. Solo en la región de origen (home region), que se elige al registrarse.
- **Impacto en los requisitos:**
  - Una VM con disco persistente conserva `carsystem.db`, así que funciona con SQLite tal como piden R2-05 y R2-08.
  - **Riesgo:** Oracle puede **recuperar instancias inactivas** (percentil 95 de CPU < 20 % durante 7 días), avisando antes por correo. Entre la jornada y el 12/12 una API con poco tráfico puede quedar marcada como inactiva: revisar el correo de la cuenta.
  - HTTPS (SEC-09) no viene incluido: hay que configurarlo (por ejemplo, un proxy inverso con certificado) y documentarlo en `despliegue.md`.
- Fuentes: [Recursos Always Free](https://docs.oracle.com/iaas/Content/FreeTier/resourceref.htm) · [Free Tier](https://docs.oracle.com/iaas/Content/FreeTier/freetier.htm) · [FAQ](https://www.oracle.com/cloud/free/faq/)

### AWS capa gratuita — R2-13, SEC-10
- **Qué aporta:** alojar la API en AWS con cuenta nueva propia.
- **Plan actual:** **USD 100 en créditos** al crear la cuenta, más hasta USD 100 por completar actividades. El plan Free dura **hasta 6 meses** o hasta agotar los créditos, y no genera cargos mientras no se cambie a un plan de pago. Solo para cuentas nuevas (quien ya tuvo una cuenta no califica).
- **Impacto en los requisitos:** sin cargos en el plan Free, pero SEC-10 pide igual **verificación en dos pasos y alerta de presupuesto**. Las páginas de AWS no coinciden sobre cuándo vencen los créditos (6 o 12 meses): ver la página de créditos en la consola de facturación.
- Fuentes: [AWS Free Tier](https://aws.amazon.com/free/) · [Anuncio julio 2025](https://aws.amazon.com/about-aws/whats-new/2025/07/aws-free-tier-credits-month-free-plan) · [Términos](https://aws.amazon.com/free/terms) · [FAQ](https://aws.amazon.com/free/faqs/)

### AWS Academy Learner Lab — R2-13
- **Qué aporta:** cuenta de AWS para estudiantes, sin tarjeta propia, entregada por la institución.
- **Límites:** presupuesto habitual de **USD 100 por estudiante** (alguna institución reporta USD 50); **sesiones de hasta 4 horas** que se reinician desde la interfaz; solo un subconjunto de servicios. **Si se excede el presupuesto, la cuenta se desactiva y se pierden todos los recursos.**
- **Impacto en los requisitos:** el jurado debe poder usar el MVP hasta el 12/12 (R2-13), y las sesiones de 4 horas pueden no garantizarlo. Confirmar con el docente si los recursos siguen accesibles fuera de sesión antes de elegir esta opción.
- Fuentes: [Guía del estudiante (PDF)](https://yogevshani.github.io/mta-bootcamp-2026/pdf/AWS%20Academy%20Learner%20Lab%20-%20Student%20Guide.pdf) · [Servicios fundamentales (PDF)](https://cyberlab.pacific.edu/courses/comp175/resources/aws-academy/AWS_Academy_Learner_Lab-Foundational_Services.pdf) · [Universidad de Michigan](https://www.its.umich.edu/computing/virtualization-cloud/amazon-web-services/aws-academy-learner-lab) · [Georgetown](https://gu-dsan.github.io/6000-fall-2023/reference/aws-academy.html)

### Render (servicios gratuitos) — R2-13, R2-05, R2-07, R2-08
- **Qué aporta:** despliegue rápido de la API desde GitHub con URL pública HTTPS.
- **Plan gratuito:** **750 horas al mes** por espacio de trabajo. El servicio **se duerme tras 15 minutos sin tráfico** y tarda cerca de un minuto en despertar. Postgres gratuito: 1 GB, uno por espacio de trabajo, **caduca a los 30 días**, sin respaldos.
- **Impacto en los requisitos:**
  - **El sistema de archivos es efímero:** los cambios locales se pierden en cada redespliegue, reinicio o suspensión. Con SQLite, **`carsystem.db` volvería a su estado inicial** (los CSV se recargan y se pierden cotizaciones, cierres y auditoría). Esto afecta R2-05, R2-08, SEC-06 y la prueba no anunciada (R4-09). Para usar Render habría que pagar un disco persistente o cambiar a Postgres, lo que modifica el stack indicado.
  - El primer acceso tras inactividad tarda cerca de un minuto, lo que choca con "precio en segundos" (R1-07, H2) si el jurado llega con el servicio dormido.
- Fuentes: [Render: Deploy for Free](https://render.com/docs/free) · [Foro: sigue durmiendo con Postgres de pago](https://community.render.com/t/web-app-keep-sleeping-after-paid-postgre/18565)

### Resumen: opción de publicación frente a los requisitos
| Opción | URL HTTPS | SQLite persistente | Disponible hasta 12/12 | Riesgo principal |
|---|---|---|---|---|
| Local (`iniciar.bat`/`.sh`) | No (la permite R2-13) | Sí | Sí, si el jurado lo levanta | Depende de la copia limpia (R5-01) |
| OCI Always Free (VM) | Configurar | Sí (disco en bloque) | Sí | Recuperación por inactividad; montar HTTPS |
| AWS Free plan | Configurar | Sí (EC2 + EBS) | Sí | Créditos y alertas de presupuesto |
| AWS Learner Lab | Configurar | Sí | Dudoso (sesiones de 4 h) | Cuenta desactivada si se excede el presupuesto |
| Render Free | Sí | **No** (efímero) | Sí, con suspensión | Pérdida de datos y arranque lento |

---

## Puntos por confirmar con los docentes
- **Sustentación:** 1.md dice *"No hay sustentación"*, 4.md dice *"Sí hay sustentación"* y la agenda de 5.md dice *"sin sustentación"*.
- **Corte de calificación:** 1.md y 2.md indican el 12/12/2026; 4.md dice que el jurado califica "hasta la hora 5 del Bootcamp".
- **KPI-05** (recuperadas tras recordatorio) no tiene una meta propia en el texto.
