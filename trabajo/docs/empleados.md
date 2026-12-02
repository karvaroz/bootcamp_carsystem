# Base de datos de empleados Carsystem

**Archivo:** [supabase/04-empleados.sql](supabase/04-empleados.sql). Se ejecuta después de `01`, `02` y `03`.
**Estado:** creada en el proyecto Supabase `uenfuqwsaerxmpycufbx` el 2026-12-01, en una sola transacción, con todos los conteos comprobados. Antes se probó en PostgreSQL local con los 9 CSV.

Complementa [modelo-datos.md](modelo-datos.md): la tabla `empleados` (E01–E09) ya existía; este script le agrega todo lo que el expediente dice de cada persona.

---

## 1. De dónde salen los datos

El expediente no trae un CSV de empleados. Todo sale del Markdown del expediente:

| Fuente | Qué aporta |
|---|---|
| [01-nuestra-empresa.md](../../fuentes/expediente-carsystem/01-nuestra-empresa.md) | Áreas y su responsabilidad, perfiles (cargo, área, año de ingreso, jefe, responsabilidades, herramientas que usa) y testimonios TES-01 a TES-09 |
| [03-operacion-comercial.md](../../fuentes/expediente-carsystem/03-operacion-comercial.md) | Responsables de cada una de las 9 etapas del proceso comercial (OPE-01) y contactos atendidos por asesor |
| [08-tecnologia-e-infraestructura.md](../../fuentes/expediente-carsystem/08-tecnologia-e-infraestructura.md) | Quién usa cada herramienta (TEC-01), equipos, matriz de accesos y prácticas de seguridad (TEC-03) |
| [10-indice-de-evidencias.md](../../fuentes/expediente-carsystem/10-indice-de-evidencias.md) | Fecha de cada testimonio y las evidencias con las que se relaciona |
| `interacciones.csv` y `pqr.csv` | La actividad de cada persona en jul–sep 2026 |

**No hay datos de contacto** de empleados (ni teléfono ni correo) y no se inventan.

## 2. Hallazgos

### Lo que cuadra

- **Contactos por asesor:** los de `hist_interacciones` coinciden exactamente con la tabla que publica el expediente: Valentina 85, Jhon Fredy 55, Andrés 40, Patricia 2 y 16 sin asesor (198 contactos entrantes). Los 6 contactos salientes de seguimiento son 2 de Valentina y 4 de Jhon Fredy.
- **Responsables de PQR:** los códigos E## de `pqr.csv` coinciden con los nombres del módulo de clientes en las 9 PQR que tienen responsable.
- **Herramientas:** lo que cada perfil dice que usa coincide con la tabla TEC-01 de tecnología.

### Contradicciones entre fuentes (D-14 a D-16 en `calidad_datos`)

| # | Qué dice una fuente | Qué dice la otra |
|---|---|---|
| D-14 | La matriz de accesos da WhatsApp Business «compartido» a los **tres** asesores | TEC-01: lo usan **Valentina y Andrés**; Jhon Fredy atiende por su WhatsApp personal |
| D-15 | La matriz de accesos: los asesores **no tienen acceso** a redes sociales | TEC-01 y el perfil de Valentina: ella **atiende los mensajes de Instagram** con la cuenta compartida |
| D-16 | TEC-01: el buzón de ventas lo comparten **tres** personas | La matriz se lo da a **cuatro** (coordinadora y tres asesores) |

Las tres apuntan a lo mismo: la matriz describe permisos «según la práctica actual, no según una política escrita», y la práctica no coincide con ella. Para el control de accesos del MVP (SEC-02) conviene partir de cuentas individuales, no de esta matriz.

### Lo que muestran los datos

| Hallazgo | Cifras |
|---|---|
| Valentina concentra la atención | 85 de 198 contactos entrantes (43 %) y 42 de 96 solicitudes de cotización (44 %) |
| Su tiempo hasta el precio es el más alto | Mediana de 7,5 h, frente a 4,0 h de Andrés y de Jhon Fredy |
| …pero atiende el canal más difícil | 34 de sus 85 contactos llegan fuera de horario (40 %); en su testimonio (TES-04) dice que el precio espera a que bodega confirme |
| Cierre por asesor | Jhon Fredy 48,3 %, Andrés 45,0 %, Valentina 42,9 %; Patricia 2 de 2 |
| Herramientas personales | Patricia y Jhon Fredy atienden por WhatsApp personal; Valentina y Kevin usan su celular personal; Jhon Fredy tiene su propia lista de precios con descuentos (TES-05) |
| Cuentas compartidas | 5 personas entran a alguna cuenta compartida: los 3 asesores, la coordinadora y la gestora de redes |
| Concentración en el proceso | Los 3 asesores participan en 7 de las 9 etapas; Óscar en 4; Hernán en ninguna |
| Gerencia | Hernán tiene 4 personas a su cargo directo; no atiende contactos registrados |

**Cuidado al usar estas cifras:** son desempeño individual. Deben verse con su contexto (canal, horario, dependencia de bodega) y `v_actividad_empleados` solo debería mostrarla la API a gerencia.

## 3. Modelo

```mermaid
erDiagram
    areas ||--o{ empleados : "area"
    empleados |o--o{ empleados : "reporta_a"
    empleados ||--o{ responsabilidades : "empleado_id"
    empleados ||--o| testimonios : "empleado_id"
    empleados ||--o{ empleado_herramientas : "empleado_id"
    herramientas ||--o{ empleado_herramientas : "herramienta_id"
    empleados ||--o{ accesos : "empleado_id"
    herramientas ||--o{ accesos : "herramienta_id"
    etapas_proceso ||--o{ etapa_responsables : "etapa"
    empleados ||--o{ etapa_responsables : "empleado_id"
    empleados |o--o{ usuarios : "empleado_id"

    areas {
        text area PK
        text responsabilidad
    }
    empleados {
        text empleado_id PK
        text nombre
        text cargo
        text area FK
        smallint desde
        text reporta_a FK
        bool externo
        smallint horas_semana
    }
    responsabilidades {
        text empleado_id PK,FK
        smallint orden PK
        text descripcion
    }
    herramientas {
        int herramienta_id PK
        text nombre UK
        text tipo
        bool es_personal
        text riesgo
    }
    empleado_herramientas {
        text empleado_id PK,FK
        int herramienta_id PK,FK
        text detalle
    }
    accesos {
        text empleado_id PK,FK
        int herramienta_id PK,FK
        text nivel
        bool compartido "calculada"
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
    testimonios {
        text testimonio_id PK
        text empleado_id FK,UK
        date fecha
        text tema
        text_array evidencias_relacionadas
    }
```

| Tabla | Filas | Qué guarda |
|---|---|---|
| `areas` | 5 | Gerencia, Comercial, Operaciones, Administración y Mercadeo, con su responsabilidad |
| `empleados` | 9 | Se le agregan `externo` y `horas_semana` (Sara Mejía: externa, 12 h por semana) y su área queda ligada a `areas` |
| `responsabilidades` | 32 | Las responsabilidades de cada perfil, en orden |
| `herramientas` | 23 | Equipos, software, cuentas y registros, con `es_personal` (3 son del empleado y en 1, la moto, no consta) y el riesgo que señala el expediente |
| `empleado_herramientas` | 28 | Lo que cada perfil dice que usa |
| `accesos` | 25 | La matriz de accesos de tecnología: una fila por persona y sistema con acceso; `compartido` se calcula |
| `etapas_proceso` | 9 | Las etapas de OPE-01 y si participa el cliente |
| `etapa_responsables` | 32 | Quién participa en cada etapa; `via_grupo` marca las filas que vienen de «Asesores» (E03, E04 y E05) |
| `testimonios` | 9 | TES-01 a TES-09: fecha, tema resumido y evidencias relacionadas. El texto del testimonio no se copia |

**Por qué `accesos` y `empleado_herramientas` van aparte:** vienen de fuentes distintas del expediente (la matriz de accesos y los perfiles) y no siempre coinciden. Guardarlas por separado deja ver esas diferencias (D-14 a D-16).

### Vistas

| Vista | Para qué |
|---|---|
| `v_empleados` | Ficha de cada persona: jefe, años en la empresa, número de responsabilidades, herramientas (y cuántas son personales), accesos compartidos, etapas del proceso y personas a cargo |
| `v_matriz_accesos` | La matriz de accesos en una fila por empleado, igual que la tabla del expediente |
| `v_actividad_empleados` | Jul–sep 2026 por persona: contactos entrantes, seguimientos, solicitudes de cotización, cierre, mediana hasta el precio, contactos fuera de horario y PQR. Solo para gerencia |

### Permisos

Las 8 tablas nuevas tienen RLS activado y la API (`carsystem_api`) solo las lee. Los roles públicos de Supabase (`anon` y `authenticated`) siguen sin acceso al esquema `carsystem`.

## 4. Cómo se relaciona con el MVP

- `usuarios.empleado_id` enlaza cada cuenta del MVP con su empleado. Según la matriz y los perfiles, las cuentas del MVP serían rol **asesor** para E02–E05 y **gerencia** para E01. Cada persona con su propia cuenta y contraseña, a diferencia de las cuentas compartidas de hoy.
- La estrella para Power BI (`analitica.dim_empleado`) sigue igual: cargo y área, sin nombres.

## 5. Consultas para revisarla en Supabase

```sql
SELECT * FROM carsystem.v_empleados ORDER BY empleado_id;
SELECT * FROM carsystem.v_matriz_accesos ORDER BY empleado_id;
SELECT * FROM carsystem.v_actividad_empleados WHERE contactos_entrantes > 0 ORDER BY contactos_entrantes DESC;
SELECT regla, registro_id, detalle FROM carsystem.calidad_datos WHERE regla IN ('D-14', 'D-15', 'D-16');
```
