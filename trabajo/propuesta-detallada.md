# Propuesta detallada: Ruta Única de Cotización para Carsystem

**Bootcamp Estud-IA · Reto Carsystem Repuestos S.A.S.**
Equipo: [NOMBRE DEL EQUIPO] · Integrantes: [NOMBRES Y DISCIPLINAS] · Borrador del 3 de noviembre de 2026

> Las cifras salen del expediente de julio a septiembre de 2026 y se citan con su código de evidencia. La empresa y sus registros son ficticios. Los nombres de herramientas son candidatos sin verificar: sus precios y condiciones deben confirmarse antes de decidir.

---

## 1. Resumen

**Problema priorizado.** Carsystem tarda en confirmar precio y disponibilidad, y no lo ve porque mide el saludo y no el precio.

**Solución única.** Una ruta donde cada solicitud, por cualquier canal, recibe un identificador, un responsable y un reloj que corre hasta enviar el precio. Marketing, atención, inventario y gerencia trabajan sobre ese mismo registro.

**Promesa al cliente.** Precio, disponibilidad y hora de entrega confirmados en menos de 6 horas.

**Por qué este problema.** Las cotizaciones con precio en menos de 6 horas cierran 76 %. Las de 6 horas o más cierran 23 %, y las que no registran precio no cerraron ninguna.

**Impacto esperado (hipótesis).** Las 51 cotizaciones lentas o sin precio suman $ 32,7 M a precio de lista y hoy cierran $ 4,9 M. Cerrar cerca del 32 % de ese valor sumaría unos $ 5,5 M por trimestre, equivalente al 20 % de crecimiento que pide OE-1.

---

## 2. Diagnóstico

### 2.1 A quién afecta

| Actor | Cómo lo vive | Evidencia |
|---|---|---|
| Talleres | Necesitan la pieza el mismo día y compran a otro si no hay respuesta | AT-01, AT-09 |
| Particulares | Comparan precios y no saben qué referencia necesitan | AT-02, AT-04 |
| Asesores | Atienden varios canales a la vez y dependen de bodega para dar el precio | TES-03, TES-04 |
| Bodega | Confirma a mano sobre una hoja que no refleja lo físico | TES-06 |
| Coordinación | Completa los viernes datos que no presenció | TES-02 |
| Gerencia | Sabe cuánto vendió, no cuánto dejó de vender ni por qué | TES-01 |

### 2.2 Observaciones (lo que dicen los datos)

**O1. El tiempo hasta el precio separa ganadas de perdidas (INT-01, COT-01).**

| Tiempo hasta el precio | Cierre total | Talleres | Particulares |
|---|---|---|---|
| Menos de 6 h | 34 de 45 (76 %) | 21 de 25 (84 %) | 13 de 20 (65 %) |
| 6 h o más | 10 de 44 (23 %) | 5 de 27 (19 %) | 5 de 17 (29 %) |
| Sin precio registrado | 0 de 7 | 0 de 2 | 0 de 5 |

El patrón se repite en WhatsApp (84 % frente a 31 %), mostrador (50 % frente a 17 %) y teléfono (50 % frente a 17 %). Instagram y correo también lo muestran, pero con muy pocos casos.

**O2. La hoja mide el saludo, no el precio.** AT-01 figura con 24 minutos y nunca recibió precio. AT-04 figura con 72 minutos y recibió precio dos días después. Valentina lo confirma en TES-04.

**O3. El inventario registrado no es confiable (INV-01).** Ninguna de las 12 referencias coincide con el conteo: 284 unidades en hoja y 127 reales. La diferencia neta es de $ 8,4 M a costo promedio. Cuatro referencias aparentan estar sobre el mínimo y en realidad están en o bajo él: FR-101, MO-201, EL-401 y FI-601.

**O4. Muchas solicitudes nunca entran al proceso (INT-01).** Hay 73 consultas sin cotización y 53 contactos sin cliente identificado. De esas consultas, 18 se derivaron a WhatsApp, 10 no tienen respuesta registrada y 2 son llamadas no contestadas.

**O5. Fuera de horario se demora el precio (INT-01).** De 198 contactos entrantes con hora, 66 llegan fuera de horario. En cotizaciones, la mediana hasta el precio es de 9 h fuera de horario y de unas 3 h en horario. Dentro de una misma franja de demora, el cierre casi no cambia: 22 % frente a 24 % cuando el precio tarda 6 h o más. La hora de llegada importa porque retrasa el precio.

**O6. La atención depende de personas y dispositivos.** Hay conversaciones y listas de precios en celulares personales (TES-05). Un chat anterior no se pudo encontrar (AT-03), y el celular de mostrador dejó de funcionar dos días (INC-03).

**O7. No hay un solo precio.** La pauta publicó $ 119.000 para una referencia cuya lista vigente es $ 128.000 (DOC-COM-06). Un cliente recibió $ 62.000 y luego $ 67.000 por el mismo filtro (AT-03).

**O8. La medición de marketing se rompe al pasar a WhatsApp (MKT-01, TES-09).**

| Campaña | Inversión | Mensajes en plataforma | Contactos registrados | Cotizaciones con origen | Ventas con origen | Valor |
|---|---|---|---|---|---|---|
| CMP-01 Vacaciones: frenos | $ 650.000 | 68 | 10 | 3 | 1 | $ 59.000 |
| CMP-02 Lluvias: baterías | $ 850.000 | 108 | 9 | 5 | 2 | $ 1.539.000 |
| CMP-03 Descuentos a talleres | Sin pauta | 38 | 6 | 6 | 4 | $ 2.855.000 |
| CMP-04 Perfil de Google | Sin pauta | 0 | 22 | 8 | 2 | $ 593.000 |
| CMP-05 Contenido orgánico | Sin pauta | 28 | 33 | 5 | 2 | $ 1.165.000 |

Las plataformas reportan 242 mensajes y hay 80 contactos con origen registrado. Estos resultados están subregistrados, así que no sirven para concluir qué campaña rinde más.

**O9. Valor de las pérdidas según el motivo anotado (COT-01, a precio de lista).**

| Motivo | Cotizaciones | Valor |
|---|---|---|
| Precio | 13 | $ 11.817.000 |
| Compró a competidor | 10 | $ 7.320.000 |
| Respuesta tardía | 10 | $ 7.006.000 |
| Sin disponibilidad | 7 | $ 4.688.000 |
| Sin seguimiento | 7 | $ 3.111.000 |
| No registrado | 5 | $ 1.614.000 |
| **Total** | **52** | **$ 35.556.000** |

### 2.3 Hipótesis (lo que creemos que lo explica)

- **H1. Causa principal.** Reducir el tiempo hasta el precio sube el cierre. Hay asociación, falta probar la causa, y el piloto está diseñado para eso.
- **H2. Motivos mal asignados.** Parte de las pérdidas por «Precio» son demora: 8 de 13 tardaron 6 h o más. El motivo lo escribe quien consolida (TES-02). AT-07 sí muestra un precio menor de la competencia, así que el precio también pesa en algunos casos.
- **H3. Cuello de botella.** La mayor espera está en confirmar referencia y stock con bodega (TES-04, TES-06).
- **H4. Falsa falta de stock.** Algunas pérdidas por «Sin disponibilidad» podrían no ser falta real de inventario. En las 7, el conteo del 30 de septiembre supera la cantidad pedida. Es un indicio débil, porque el conteo es de otra fecha y AT-05 muestra un problema de compatibilidad.

### 2.4 Límites de la evidencia

- INT-01 es una base reconstruida y puede estar incompleta.
- El corte de 6 horas salió de este análisis, no del expediente.
- La muestra es de un trimestre y 96 cotizaciones.
- Los valores perdidos están a precio de lista, sin descuentos.
- El plan 2027 pide llegar a una de cada tres ventas a particulares en valor, pero los datos ya muestran 41 %. Conviene aclarar esa meta con gerencia.

---

## 3. La solución

### 3.1 Principios

1. **Una sola ruta, no siete herramientas** (GER-01).
2. **Comprar lo común y programar solo lo que falta,** porque no hay personal técnico interno (GER-02).
3. **El asesor sigue siendo la cara del servicio.** La IA prepara y la persona decide, como pide el equipo comercial.
4. **Medir primero.** El reloj se instala antes de cualquier otra mejora.
5. **Ningún canal se detiene** durante la transición (GER-02).

### 3.2 La ruta de una solicitud

```mermaid
flowchart LR
    A[Atraer<br/>buscador y enlace con campaña] --> B[Recibir<br/>bandeja, ID y responsable]
    B --> C[Confirmar<br/>IA sugiere, asesor valida stock]
    C --> D[Cotizar<br/>precio único y hora de entrega]
    D --> E[Entregar<br/>estado y seguimiento]
    E --> F[Decidir<br/>tablero único]
    F -->|ajusta pauta, compras y turnos| A
```

El reloj cubre desde **Recibir** hasta **Cotizar**. La seguridad aplica a toda la ruta.

| Etapa | Qué cambia | Qué queda registrado |
|---|---|---|
| Atraer | El cliente busca por vehículo y entra a WhatsApp con un mensaje ya escrito y un código de campaña | Campaña, referencia y vehículo |
| Recibir | Todos los canales llegan a una bandeja, y mostrador y teléfono se registran con una ficha rápida | Hora del primer mensaje, canal y responsable |
| Confirmar | La IA propone la referencia y el asesor valida contra stock calculado | Referencia confirmada y stock consultado |
| Cotizar | El botón «Enviar precio» usa el precio único y la hora de la ruta prometida | Hora del precio, valor y entrega prometida |
| Entregar | Bodega y mensajero marcan salida y entrega, y el asesor responde el estado sin llamar a bodega | Horas de salida y entrega |
| Seguir | Se programa un contacto posventa, y quien atendió elige el motivo si no hubo venta | Satisfacción y motivo real |
| Decidir | Gerencia ve un tablero semanal sin consolidación manual | Indicadores de la sección 7 |

### 3.3 Fuera de horario

No se propone atención humana 24 horas. Un mensaje automático avisa cuándo se responderá y pide vehículo, pieza y urgencia. Esas solicitudes abren la cola de la mañana siguiente, ya con la referencia sugerida. La guardia de sábado por la tarde y domingo queda como decisión de gerencia, porque tiene costo laboral.

### 3.4 Qué no se propone

- Una aplicación propia ni un sistema empresarial a medida.
- Reemplazar el software contable o la facturación electrónica.
- Un chatbot que responda solo con precios o compatibilidades.
- Más inversión en pauta antes de poder medir su retorno.

---

## 4. Propuesta por disciplina

### 4.1 Marketing Digital Integral y Gestión de Comunidades

- **Software:** enlaces a WhatsApp con código de campaña, anuncios Click-to-WhatsApp, UTM y GA4.
- **Qué resuelve:** une pauta, contacto, cotización y venta (TES-09, MKT-01).
- **Comunidad:** las respuestas guardadas pasan a incluir enlace directo al chat, que hoy falta (DOC-COM-05). Los comentarios con pregunta de precio reciben el mismo enlace.
- **Entregable del bootcamp:** convención de códigos de campaña y embudo rediseñado de CMP-02.

### 4.2 E-Commerce, Emprendimiento e Innovación Digital

- **Software:** buscador público por marca, línea, modelo y año, conectado a WhatsApp, más el catálogo de WhatsApp actualizado.
- **Qué resuelve:** hoy no hay sitio web, catálogo público ni precios (RES-06, AT-02).
- **Modelo:** primero solicitud asistida y después pago en línea. Una pasarela como Wompi o Mercado Pago queda para una fase posterior, cuando el stock sea confiable.
- **Talleres:** los descuentos pasan de listas personales (TES-05) a reglas por cliente, autorizadas por coordinación.
- **Entregable del bootcamp:** maqueta del buscador y modelo de valor para talleres y particulares.

### 4.3 Creación y Producción Estratégica de Contenidos Digitales

- **Software:** Canva con plantillas de marca y un calendario como Metricool.
- **Qué resuelve:** los reels educativos logran 7,1 % de interacción y las imágenes de disponibilidad general 1,8 % (MKT-02). Estas últimas no informan compatibilidad ni precio (DOC-COM-01).
- **Regla:** todo precio publicado sale del catálogo único, para evitar casos como DOC-COM-06.
- **Línea editorial:** «¿Sirve para tu carro?», señales de falla y guías de cambio, siempre con enlace al buscador.
- **Entregable del bootcamp:** tres piezas de ejemplo y un calendario de un mes.

### 4.4 IA Aplicada y Automatización de Procesos con IA Generativa

- **Software:** API de un modelo de lenguaje, como Claude, con salida estructurada y consulta a la tabla de compatibilidad.
- **Qué resuelve:** reduce la espera en la etapa de identificación y protege a los asesores con menos experiencia (OPE-01, PQR-02).
- **Entregable del bootcamp:** flujo probado con las conversaciones reales del expediente.

**Flujo:**

1. Extrae vehículo, pieza, cantidad y urgencia del mensaje.
2. Consulta la tabla `compatibilidades`, sin deducir de memoria.
3. Consulta stock y precio en la base.
4. Redacta la respuesta y señala lo que debe confirmarse.
5. El asesor edita y aprueba.

**Ejemplo de salida para AT-05:**

```json
{
  "vehiculo": { "marca": "Chevrolet", "linea": "Sail", "anio": null, "motor": null },
  "pieza": "Batería 60 Ah",
  "cantidad": 2,
  "urgencia": "hoy",
  "sku_candidato": "EL-401",
  "confianza": "media",
  "confirmar_con_asesor": ["polaridad y borne según vehículo"],
  "datos_faltantes": ["año del vehículo"]
}
```

**Reglas de seguridad:**

- Ningún mensaje con precio o compatibilidad sale sin aprobación humana.
- Si la tabla no tiene respuesta, la IA lo dice y pasa el caso al asesor.
- A la IA se envía solo lo necesario, sin teléfonos ni documentos.
- Si el servicio falla, la bandeja sigue funcionando sin IA.

**Evaluación antes de usarla:**

- Conjunto de prueba: AT-01 a AT-09 y EM-01 a EM-03, más casos que escriban los asesores.
- Modo sombra durante enero: sugiere, pero el asesor trabaja como siempre, y se compara el resultado.
- Medidas: referencia correcta, datos faltantes detectados y tiempo ahorrado. Los umbrales se fijan con la línea base del modo sombra.

### 4.5 Desarrollo Web y Aplicaciones con JavaScript Full Stack

- **Software comprado:** bandeja compartida para WhatsApp, Instagram y Facebook, como Chatwoot alojado o Treble.
- **Software propio:** ficha de solicitud y buscador con Next.js, TypeScript y Supabase (PostgreSQL con autenticación y permisos por fila).
- **Qué resuelve:** un solo registro de cada solicitud y la captura automática de la hora del precio (TES-04, AT-03).
- **Integración:** los webhooks de la bandeja crean la solicitud, y el botón «Enviar precio» guarda la hora y envía el mensaje.
- **Mantenimiento:** poco código, documentado y a cargo del soporte externo por horas.
- **Entregable del bootcamp:** prototipo navegable de la ficha y del buscador, no un sistema productivo.

**Modelo de datos mínimo (PostgreSQL):**

```sql
CREATE TABLE clientes (
  id                 TEXT PRIMARY KEY,
  nombre             TEXT NOT NULL,
  segmento           TEXT CHECK (segmento IN ('Taller', 'Particular')),
  autoriza_datos_at  TIMESTAMPTZ
);

CREATE TABLE productos (
  sku           TEXT PRIMARY KEY,
  nombre        TEXT NOT NULL,
  categoria     TEXT,
  precio_lista  INTEGER NOT NULL,
  stock_minimo  INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE compatibilidades (
  id          BIGSERIAL PRIMARY KEY,
  sku         TEXT NOT NULL REFERENCES productos (sku),
  marca       TEXT NOT NULL,
  linea       TEXT NOT NULL,
  anio_desde  INTEGER,
  anio_hasta  INTEGER,
  motor       TEXT,
  nota        TEXT
);

CREATE TABLE movimientos_stock (
  id          BIGSERIAL PRIMARY KEY,
  sku         TEXT NOT NULL REFERENCES productos (sku),
  tipo        TEXT NOT NULL CHECK (tipo IN ('entrada', 'salida', 'devolucion', 'garantia', 'ajuste_conteo')),
  cantidad    INTEGER NOT NULL,
  usuario_id  TEXT NOT NULL,
  creado_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE solicitudes (
  id                BIGSERIAL PRIMARY KEY,
  canal             TEXT NOT NULL,
  campana_id        TEXT,
  cliente_id        TEXT REFERENCES clientes (id),
  responsable_id    TEXT,
  sku               TEXT REFERENCES productos (sku),
  cantidad          INTEGER,
  estado            TEXT NOT NULL DEFAULT 'nueva'
                    CHECK (estado IN ('nueva', 'identificando', 'confirmando', 'precio_enviado', 'ganada', 'perdida')),
  motivo_perdida    TEXT,
  valor_cotizado    INTEGER,
  entrega_prometida TIMESTAMPTZ,
  first_message_at  TIMESTAMPTZ NOT NULL,
  first_reply_at    TIMESTAMPTZ,
  price_sent_at     TIMESTAMPTZ,
  CHECK (estado <> 'perdida' OR motivo_perdida IS NOT NULL)
);

CREATE TABLE ventas (
  id            BIGSERIAL PRIMARY KEY,
  solicitud_id  BIGINT NOT NULL REFERENCES solicitudes (id),
  factura       TEXT,
  valor         INTEGER NOT NULL,
  salida_at     TIMESTAMPTZ,
  entrega_at    TIMESTAMPTZ
);

-- El stock se calcula, no se edita. Las salidas se guardan con cantidad negativa.
CREATE VIEW stock_actual AS
SELECT sku, SUM(cantidad) AS unidades
FROM movimientos_stock
GROUP BY sku;
```

### 4.6 Cloud Computing, Redes y Ciberseguridad Esencial

| Riesgo actual | Control propuesto | Evidencia |
|---|---|---|
| Sesiones y contraseñas compartidas | Cuentas individuales y gestor de contraseñas, como Bitwarden | TEC-03 |
| Sin verificación en dos pasos | Activarla en correo, redes, bandeja y base de datos | TEC-03 |
| Hojas en la cuenta personal de la coordinadora | Mover archivos y correo a una cuenta de empresa, como Google Workspace | TEC-01 |
| Fraude por correo | SPF, DKIM, DMARC y protocolo de doble verificación de cambios bancarios | INC-04 |
| Copias manuales e irregulares | Copia automática diaria en otra ubicación y prueba de restauración mensual | TES-08 |
| Un celular como punto único de falla | Bandeja en la nube con acceso desde varios equipos | INC-03 |
| Cortes de internet | Respaldo 4G y formulario en papel con captura posterior | INC-01 |
| Equipos sin soporte | Actualizar o reemplazar los dos PC afectados y unificar antivirus | INC-05, TEC-03 |
| Red única para empleados y clientes | Separar la red de invitados | Módulo de tecnología, conectividad |
| Autorización de datos sin registro | Registrar fecha y canal de autorización por cliente, según la ley colombiana | CLI-01, GER-02 |

**Entregable del bootcamp:** arquitectura objetivo, matriz de permisos por rol y plan de contingencia de una página.

### 4.7 Análisis y Visualización de Datos para la Toma de Decisiones

- **Software:** vistas SQL sobre la base y un tablero en Looker Studio.
- **Qué resuelve:** gerencia decide sin esperar la consolidación del viernes (TES-01, TES-02).
- **Calidad:** conteos cíclicos semanales de las referencias de mayor movimiento, y exactitud de inventario como indicador.
- **Prueba de causa:** comparación antes y después por canal y segmento, más un grupo de comparación si el piloto entra por etapas.
- **Entregable del bootcamp:** línea base calculada y maqueta del tablero.

**Consulta del indicador principal:**

```sql
SELECT
  date_trunc('week', first_message_at) AS semana,
  COUNT(*) AS solicitudes,
  ROUND(100.0 * COUNT(*) FILTER (
    WHERE price_sent_at - first_message_at < INTERVAL '6 hours'
  ) / COUNT(*), 1) AS pct_precio_menos_6h,
  percentile_cont(0.5) WITHIN GROUP (
    ORDER BY EXTRACT(EPOCH FROM price_sent_at - first_message_at) / 3600
  ) AS mediana_horas_precio,
  ROUND(100.0 * COUNT(*) FILTER (WHERE estado = 'ganada') / COUNT(*), 1) AS pct_cierre
FROM solicitudes
GROUP BY 1
ORDER BY 1;
```

El reloj usa horas corridas para poder compararse con la línea base. Las horas hábiles se reportan aparte.

---

## 5. Plan de implementación

La gerencia pide un piloto visible en 90 días y ningún cambio grande en diciembre (GER-02). Contando desde el 3 de noviembre, el plazo termina el 1 de febrero de 2027.

| Fase | Fechas | Qué se hace | Resultado visible |
|---|---|---|---|
| 0. Línea base y seguridad | 3 al 13 nov | Dos pasos, cuentas individuales, cuenta de empresa, copia automática y convención de códigos de campaña | Riesgos críticos cerrados |
| 1. Bandeja y reloj | 16 al 30 nov | Bandeja en WhatsApp de mostrador e Instagram, ficha de solicitud y capacitación | Primer dato real de tiempo hasta el precio |
| Pausa de temporada alta | 1 al 31 dic | Sin cambios grandes, solo ajustes menores, conteos y capacitación corta en jornada | Inventario depurado y equipo entrenado |
| 2. Inventario, IA y tablero | 4 al 29 ene | Movimientos de stock con etiquetas y lector, tabla de compatibilidad, IA en modo sombra, tablero y buscador | Stock calculado y tablero semanal |
| Revisión del piloto | 1 feb | Comparar indicadores contra línea base y decidir si se escala | Decisión de gerencia |
| 3. Escala | Desde feb | Teléfono, correo, talleres de ruta, IA con aprobación, pauta medida y pago en línea si se justifica | Ruta completa |

**Migración de los talleres.** Los números personales no se apagan de golpe. Cada asesor registra sus conversaciones nuevas en la ficha, y los contactos pasan al número de empresa por etapas, avisando al taller (TES-05).

**Capacitación.** Sesiones cortas dentro de la jornada, con un referente por área. El lector de códigos de barras ya comprado se reutiliza con etiquetas impresas.

---

## 6. Personas y presupuesto

### 6.1 Personas

| Rol | Quién | Responsabilidad |
|---|---|---|
| Dueña del proceso | Patricia Londoño | Reglas, motivos y descuentos; sus viernes de consolidación quedan libres |
| Dueño del inventario | Óscar Betancur | Movimientos y conteos |
| Responsable de seguridad y copias | Diana Cardona | Cuentas, copias y protocolo de pagos |
| Patrocinador | Hernán Castaño | Decisiones y revisión semanal del tablero |
| Soporte técnico | Proveedor externo por horas | Integraciones y mantenimiento |

**Contratación.** GER-02 permite una como máximo. La recomendación es no usarla al inicio y decidirlo con los datos del piloto, porque un salario podría consumir buena parte del presupuesto. Si los datos muestran que falta capacidad de atención, se contrataría para ese punto.

### 6.2 Presupuesto

El límite es de $ 38 M para el primer año, unos $ 3,17 M al mes, con preferencia por pagos mensuales (GER-02). **Los valores están pendientes: esta propuesta no los inventa.**

| Concepto | Tipo | Valor anual |
|---|---|---|
| Bandeja compartida, por usuario | Mensual | [COTIZAR] |
| Mensajes de WhatsApp Business Platform | Según uso | [COTIZAR] |
| Correo y archivos de empresa, por usuario | Mensual | [COTIZAR] |
| Gestor de contraseñas | Mensual | [COTIZAR] |
| Base de datos y alojamiento web | Mensual | [COTIZAR] |
| Consumo de API de IA | Según uso | [COTIZAR] |
| Desarrollo inicial de ficha y buscador | Pago por hitos | [COTIZAR] |
| Soporte externo por horas | Mensual | [COTIZAR] |
| Respaldo 4G, UPS y etiquetas | Una vez | [COTIZAR] |
| Actualización de dos PC sin soporte | Una vez | [COTIZAR] |
| **Reserva del 10 %** | | **$ 3.800.000** |
| **Disponible para lo anterior** | | **$ 34.200.000** |

**Si el total supera el límite,** se recorta en este orden: pago en línea, IA, buscador público. El reloj, la bandeja y la seguridad no se recortan.

---

## 7. Indicadores

Las líneas base salen del trimestre de julio a septiembre de 2026. Las metas son propuestas del equipo y deben validarse con gerencia.

| Indicador | Línea base | Meta del piloto | Fuente |
|---|---|---|---|
| Cotizaciones con precio en menos de 6 h | 47 % (45 de 96) | 75 % | INT-01 |
| Mediana hasta el precio | 4 h 50 min | Menos de 3 h | INT-01 |
| Cierre de cotizaciones | 45,8 % | Definir tras el piloto | COT-01 |
| Contactos con origen registrado | 80 de 204 (39 %) | 90 % | INT-01 |
| Consultas sin cotización ni seguimiento | 73 | Reducir a la mitad | INT-01 |
| Referencias que coinciden con el conteo | 0 de 12 | 10 de 12 | INV-01 |
| Diferencia absoluta de unidades | 161 | Menos de 30 | INV-01 |
| Pérdidas con motivo dado por quien atendió | Sin medir | 100 % | TES-02 |
| Ventas con seguimiento posventa | 6 de 44 (14 %) | 50 % | INT-01 |
| Cuentas con verificación en dos pasos | Ninguna en correo ni redes | 100 % | TEC-03 |
| Días desde la última copia verificada | Sin copia desde el 14 ago hasta el cierre | Menos de 1 | TES-08 |

**Criterio de éxito.** El piloto funciona si sube el porcentaje con precio en menos de 6 horas y el cierre mejora frente a la línea base en los mismos canales. Si baja el tiempo y el cierre no cambia, H1 queda debilitada y deben revisarse precio y disponibilidad.

---

## 8. Riesgos

| Riesgo | Efecto | Mitigación |
|---|---|---|
| Resistencia de asesores | No registran y los datos fallan | Mostrar que el sistema elimina trabajo manual y que la IA no reemplaza el trato |
| Asesor de talleres sin migrar | La cartera sigue en un celular personal | Migración por etapas, acordada con él, y descuentos en reglas compartidas |
| Migración del número de WhatsApp | Interrumpe la atención | Probar antes con un número secundario y confirmar el procedimiento con el proveedor |
| Sugerencia errónea de la IA | Pieza incorrecta o reclamo | Consulta a tabla, aprobación humana y modo sombra |
| Datos de compatibilidad incompletos | Búsquedas sin resultado | Empezar por las 12 referencias y remitir los vacíos al asesor |
| Reloj medido con poca disciplina | El indicador engaña otra vez | La hora se guarda sola con el botón, no se digita |
| Inventario sin disciplina de registro | El stock vuelve a desviarse | Salidas al momento, conteos cíclicos y dueño claro |
| Corte de internet o de energía | Sin bandeja ni consulta de stock | Respaldo 4G, UPS y formulario en papel |
| Filtración de datos personales | Daño legal y reputacional | Permisos por rol, datos mínimos, registro de autorización y dos pasos |
| Costos sobre el presupuesto | La propuesta deja de ser viable | Cotizar antes de decidir y aplicar el orden de recorte |
| Dependencia del proveedor externo | Fallas sin quien las atienda | Poco código, documentación y acceso a cargo de la empresa |

---

## 9. Respuestas a las preguntas del comité

1. **¿Qué problema priorizaron y qué evidencia lo demuestra?** La demora en confirmar precio y disponibilidad, invisible porque se mide el saludo. Lo muestran INT-01, COT-01, AT-01, AT-04 y TES-04.
2. **¿Cómo se conectan las partes en una sola experiencia?** Todas usan la misma solicitud, desde el enlace de campaña hasta el tablero.
3. **¿Qué se implementaría primero y por qué?** Seguridad básica, bandeja y reloj, porque sin medición real no se puede mejorar ni probar nada, y son posibles antes de diciembre.
4. **¿Qué indicador mostraría que el cambio funciona?** El porcentaje de cotizaciones con precio en menos de 6 horas, hoy 47 %, acompañado del cierre, hoy 45,8 %.
5. **¿Qué riesgo operativo o de seguridad debe gestionarse?** La dependencia de cuentas compartidas y dispositivos personales (TEC-03, TES-05, INC-03, INC-04).

---

## 10. Conclusiones y siguiente paso

Medir el saludo esconde el problema. Lo urgente es responder con certeza, no sumar canales ni herramientas.

**Siguiente paso:** medir el tiempo hasta el precio desde ya, cotizar las herramientas y confirmar con gerencia las metas de la sección 7.

---

## 11. Evidencias citadas

- **Conversaciones y correos:** AT-01, AT-02, AT-03, AT-04, AT-05, AT-07, AT-09, EM-01, EM-02, EM-03.
- **Testimonios:** TES-01, TES-02, TES-03, TES-04, TES-05, TES-06, TES-08, TES-09.
- **Reseñas y mensajes:** RES-06, DOC-COM-01, DOC-COM-05, DOC-COM-06.
- **Reclamos e incidentes:** PQR-02, INC-01, INC-03, INC-04, INC-05.
- **Tecnología y gerencia:** TEC-01, TEC-03, GER-01, GER-02, OPE-01.
- **Bases de datos:** COT-01, CLI-01, INV-01, INT-01, MKT-01, MKT-02.

Fuente completa: [fuentes/expediente-carsystem/10-indice-de-evidencias.md](../fuentes/expediente-carsystem/10-indice-de-evidencias.md).
