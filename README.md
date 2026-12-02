# Carsystem 360 · Bootcamp Estud-IA (ESUMER)

Datos, análisis y diseño de **Carsystem 360**, una aplicación que cotiza repuestos automotrices en segundos para una empresa que hoy tarda horas en confirmar un precio.

> La empresa, las personas y los registros del caso son ficticios.

**Este repositorio no contiene el código de la aplicación.** Contiene el expediente del caso, los datos oficiales, los scripts SQL del modelo y el diseño. La aplicación y su Terraform están en [`carsystem-mesa-tbd`](https://github.com/karvaroz/carsystem-mesa-tbd) (repositorio privado).

## El problema

Carsystem mide cuánto tarda en saludar al cliente, no cuánto tarda en darle el precio. En los datos de julio a septiembre de 2026:

| Hallazgo | Cifra |
|---|---|
| Mediana hasta la primera respuesta | 4 h |
| Mediana hasta enviar el precio | 4 h 50 min |
| Cierre cuando el precio sale en menos de 6 h | 76 % |
| Cierre cuando tarda 6 h o más | 23 % |
| Unidades en el sistema frente a las contadas en bodega | 284 frente a 127 |

El análisis completo está en la [propuesta detallada](trabajo/propuesta-detallada.md) y en el [modelo de datos](trabajo/docs/modelo-datos.md).

## Qué hace la aplicación

- **Catálogo con cotización automática:** el cliente elige su vehículo y la referencia, y recibe el precio por correo.
- **Bandeja del asesor:** recibe lo que no se puede cotizar solo, con urgencia y borrador de respuesta sugeridos por IA.
- **Cierre de la venta:** descuenta las existencias.
- **Agente de WhatsApp:** consulta la cotización, propone alternativas y pasa la compra confirmada a un vendedor.
- **Gerencia:** precios, usuarios, segmentos de clientes (RFM), auditoría e indicadores para Power BI.

**Qué decide la IA y qué no.** Gemini clasifica la urgencia y redacta el borrador de la bandeja; el asesor lo revisa antes de enviarlo. El precio siempre lo calcula la API, y un borrador que contenga cifras de dinero se descarta. A Gemini no se le envían los campos de nombre, correo ni teléfono. Los correos y teléfonos que el cliente escriba en el mensaje se ocultan; un nombre escrito ahí sí llega. Si Gemini falla, la bandeja sigue funcionando sin borrador.

## Tecnología

| Capa | Herramientas |
|---|---|
| Interfaz | Next.js, React, TypeScript, Tailwind CSS y shadcn/ui, exportada como sitio estático |
| API | Python, FastAPI, psycopg 3, Docker |
| Base de datos | PostgreSQL 17, con reglas de negocio, auditoría y seguridad por fila (RLS) en la propia base |
| IA y automatización | Gemini, Make (correos y WhatsApp) |
| Infraestructura | AWS `us-east-2`, Terraform, GitHub Actions |
| Pruebas | pytest, lint y tipos de la interfaz, `terraform validate`, tflint y una batería de ataques SQL |

## Infraestructura en la nube

Todo corre en AWS. CloudFront es la única entrada pública: el balanceador, los servidores y la base están en subredes privadas.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 320, "nodeSpacing": 35, "rankSpacing": 45}}}%%
flowchart TB
    USR["Navegador<br/>clientes, asesores y gerencia"]
    INT["Make (agente de WhatsApp)<br/>y Power BI (indicadores)"]
    CF["<b>CloudFront</b><br/>HTTPS y encabezados de seguridad"]
    S3F[("<b>S3</b> privado<br/>interfaz estática")]

    subgraph VPC["VPC · us-east-2 · zonas 2a y 2b"]
        subgraph APP["Subredes privadas de aplicación"]
            ALB["<b>ALB</b> interno"]
            EC2["<b>EC2 Auto Scaling</b> · 1 a 2 t3.micro<br/>Docker con FastAPI"]
        end
        subgraph DAT["Subredes privadas de datos"]
            RDS[("<b>RDS PostgreSQL 17</b><br/>una zona, sin ruta a Internet")]
        end
        subgraph PUB["Subredes públicas"]
            NAT["<b>NAT Gateway</b> regional"]
        end
        IGW["<b>Internet Gateway</b>"]
    end

    SRV["<b>Servicios de AWS</b><br/>ECR · imagen Docker<br/>SSM · secretos y acceso sin SSH<br/>CloudWatch · logs"]
    EXT["<b>Servicios externos</b><br/>Gemini · urgencia y borrador<br/>Make · envío de correos"]

    USR -->|HTTPS| CF
    INT -->|"HTTPS, /api/*"| CF
    CF -->|"/* con OAC"| S3F
    CF -->|"/api/* por VPC origin"| ALB
    ALB -->|"puerto 8000"| EC2
    EC2 -->|"5432, TLS verificado"| RDS
    EC2 -->|"solo salida"| NAT
    NAT --> IGW
    IGW --> SRV
    IGW --> EXT

    classDef red fill:#6D3FC4,stroke:#4A2A8A,color:#fff
    classDef computo fill:#B34A08,stroke:#7A3406,color:#fff
    classDef datos fill:#2E5FD0,stroke:#1B3C8A,color:#fff
    classDef archivos fill:#3F7A1D,stroke:#28500F,color:#fff
    classDef otros fill:#4B5563,stroke:#1F2937,color:#fff
    class CF,NAT,IGW,ALB red
    class EC2 computo
    class RDS datos
    class S3F archivos
    class USR,INT,EXT,SRV otros
```

El diagrama omite el endpoint de gateway de S3, que evita pasar por el NAT el tráfico de los servidores hacia S3.

### Despliegue y monitoreo

Un push nunca despliega. Una persona lanza el flujo *Desplegar* sobre `main`, y este exige que el CI haya pasado para ese mismo commit. Terraform también se aplica a mano.

```mermaid
flowchart LR
    DEV["Una persona<br/>lanza Desplegar"] --> GHA["<b>GitHub Actions</b>"]
    GHA -->|"OIDC, sin claves permanentes"| ROL["<b>IAM</b><br/>rol de despliegue"]
    ROL -->|"1 · imagen"| ECR["<b>ECR</b>"]
    ROL -->|"2 · etiqueta"| SSM["<b>SSM</b>"]
    ROL -->|"3 · interfaz"| S3["<b>S3</b> + invalidar CloudFront"]
    ROL -->|"4 · instance refresh"| ASG["<b>EC2 Auto Scaling</b>"]

    TF["<b>Terraform</b><br/>aplicado a mano"] -->|"estado con bloqueo"| EST[("<b>S3</b><br/>estado")]
    CW["<b>CloudWatch</b><br/>alarmas de ALB, EC2 y RDS"] --> SNS["<b>SNS</b>"] --> MAIL["Correo del equipo"]
    BUD["<b>AWS Budgets</b><br/>avisos al 50, 80 y 100 %"] --> MAIL
```

### Decisiones y sus costos

| Decisión | Por qué | Qué se sacrifica |
|---|---|---|
| Un solo origen: CloudFront sirve la interfaz y `/api/*` | La sesión y la protección CSRF funcionan sin CORS, y nadie puede saltarse CloudFront | El tramo CloudFront → ALB va por HTTP dentro de la red de AWS hasta tener dominio y certificado propios |
| RDS en una zona y un servidor mínimo | El proyecto usa los créditos del plan gratuito | No hay alta disponibilidad. Se activa cambiando variables de Terraform |
| RDS en lugar de Aurora | Costo estimado de 14 USD al mes frente a 44 | Escalar la base exige cambiar de instancia |
| Secretos en SSM Parameter Store | No tiene costo y los valores no quedan en el estado de Terraform | No hay rotación automática |
| Reglas de negocio también en PostgreSQL | Un error de la API no puede vender por debajo del mínimo ni borrar la auditoría | Más lógica en SQL que mantener y probar |

El costo estimado es de unos 80 USD al mes a precio de lista (diciembre de 2026). El entorno es temporal: se publica para la evaluación del bootcamp, hasta el 12 de diciembre de 2026, y después se destruye.

## Cómo probar el modelo de datos

Solo se necesitan Git y Docker. Estos comandos crean una base PostgreSQL local y desechable con los datos del caso. Usan una terminal Bash (Linux, macOS o WSL).

**1. Clonar el repositorio**

```bash
git clone https://github.com/karvaroz/bootcamp_carsystem.git
cd bootcamp_carsystem
```

**2. Levantar PostgreSQL y crear los roles que en Supabase ya existen o se crean aparte**

```bash
docker run -d --rm --name carsystem-datos -e POSTGRES_PASSWORD=local \
  -v "$PWD":/repo:ro -w /repo postgres:17
until docker exec carsystem-datos pg_isready -h 127.0.0.1 -U postgres; do sleep 1; done
docker exec carsystem-datos psql -U postgres \
  -c "CREATE ROLE carsystem_api" -c "CREATE ROLE anon" -c "CREATE ROLE authenticated"
```

**3. Crear el esquema y cargar los 9 CSV**

```bash
for s in 01-esquema 02-carga 03-estrella 04-empleados 05-endurecimiento; do
  docker exec carsystem-datos psql -U postgres -q -v ON_ERROR_STOP=1 \
    -f "trabajo/docs/supabase/$s.sql" || break
done
```

**4. Consultar los tiempos de respuesta**

```bash
docker exec carsystem-datos psql -U postgres -c "SELECT * FROM carsystem.v_kpi_tiempos"
```

**5. Correr la batería de ataques** (no modifica los datos; `resistido = t` significa que la base se defendió)

```bash
docker exec carsystem-datos psql -U postgres -f trabajo/docs/supabase/pruebas/ataques.sql
```

Para borrar todo: `docker stop carsystem-datos`. Para cargarlo en Supabase, siga la [guía paso a paso](trabajo/docs/modelo-datos.md#5-cómo-subir-las-bases-a-supabase).

## Estructura del repositorio

```text
bootcamp_carsystem/
├── datos/                  9 CSV oficiales
├── fuentes/                Material oficial del bootcamp
│   ├── bootcamp2-guia/
│   ├── expediente-carsystem/
│   └── portal-esumer/
└── trabajo/                Trabajo propio
    ├── bootcamp2/          Requisitos, plan y diseño
    ├── docs/               Modelo de datos, seguridad y SQL
    └── propuesta-detallada.md
```

| Carpeta | Reglas |
|---|---|
| [`datos/`](datos/) | Fuente de verdad de los datos. Byte a byte como se descargaron (UTF-8 con BOM, CRLF). Las tablas de `fuentes/expediente-carsystem/datos/` son una copia legible |
| [`fuentes/`](fuentes/) | No se edita. Solo se corrigen errores de transcripción. Ver [fuentes/README.md](fuentes/README.md) |
| [`trabajo/`](trabajo/) | Se edita libremente. Cita las fuentes por ruta |

## Documentación

| Tema | Documento |
|---|---|
| Diagnóstico y solución propuesta | [Propuesta detallada](trabajo/propuesta-detallada.md) |
| Requisitos y plan | [Requisitos](trabajo/bootcamp2/REQUIREMENTS.md) · [Plan de implementación](trabajo/bootcamp2/IMPLEMENTATION-PLAN.md) |
| Diseño inicial del MVP | [Juego de diseño T-01](trabajo/bootcamp2/T-01-diseno/README.md) |
| Datos | [Modelo](trabajo/docs/modelo-datos.md) · [Limpieza](trabajo/docs/limpieza-datos.md) · [Estrella para Power BI](trabajo/docs/modelo-estrella.md) · [Empleados](trabajo/docs/empleados.md) |
| Seguridad | [Ataques a la base de datos](trabajo/docs/seguridad/ataques-base-de-datos.md) · [Modelo de amenazas](trabajo/bootcamp2/T-01-diseno/threat-model.md) |

El diseño T-01 es anterior a la construcción: propone SQLite y publicación local. La aplicación terminó en PostgreSQL y AWS, como muestra este README.

## Seguridad

- No se publican contraseñas, claves ni cadenas de conexión. No las incluya en un commit, un issue ni un pull request.
- La API se conecta a la base con un rol de permisos mínimos, que no puede cambiar el esquema ni borrar la auditoría.
- Si encuentra una vulnerabilidad, no abra un issue público. Escriba en privado a [@karvaroz](https://github.com/karvaroz).

## Estado

- [x] Análisis de los datos y modelo en PostgreSQL
- [x] Aplicación con cotización automática, bandeja y agente de WhatsApp
- [x] Infraestructura en AWS con Terraform y primer despliegue
- [ ] Fotos de productos y solicitudes, con subida directa a S3
- [ ] Retiro del entorno de AWS después de la evaluación

## Contribuir

Cree una rama desde `main`, haga un cambio por pull request y respete las reglas de cada carpeta. Si una cifra cambia, cite el archivo del que sale.

## Licencia

El repositorio no tiene una licencia definida. El material de `fuentes/` y `datos/` proviene del bootcamp de ESUMER.
