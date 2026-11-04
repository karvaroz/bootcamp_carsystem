# Tecnología e infraestructura

Fuente: https://consultatumesa.netlify.app/#informacion (módulo `#tecnologia`) · *Diagnóstico tecnológico · TEC-01 a TEC-04*

Las herramientas, equipos, accesos y respaldos con los que opera Carsystem hoy, y los incidentes del trimestre. La información es descriptiva y no incluye credenciales ni detalles técnicos sensibles.

## Diagnóstico (TEC-01 a TEC-04)

### TEC-01 · Herramientas desconectadas

Hojas compartidas para inventario y cotizaciones, software contable, correo y WhatsApp. La información pasa de una a otra de forma manual.

### TEC-02 · Operación dependiente del personal

Los registros se actualizan según las rutinas de cada persona. La gerencia no tiene un tablero único del estado del servicio.

### TEC-03 · Controles y prácticas

Accesos compartidos, permisos amplios de edición, sin verificación en dos pasos y respaldos manuales irregulares.

### TEC-04 · Restricciones

Cualquier cambio debe crecer por fases, mantener costos operativos razonables y no interrumpir la atención durante la transición.

## Arquitectura tecnológica actual (cómo circula la información)

Diagrama interactivo (leyenda: *Flujo automático* · *Traspaso manual* · *Dispositivo personal*; tipos: Canal, Equipo, Registro, Sistema / copia). *Pase el cursor o toque un elemento para resaltar sus conexiones y ver cómo viaja la información.*

Nodos del diagrama:

| Id | Elemento | Tipo | Columna | Dispositivo personal |
|---|---|---|---|---|
| `ig` | Instagram y Facebook | Canal | 0 |  |
| `gg` | Perfil de Google | Canal | 0 |  |
| `wa` | WhatsApp Business | Canal | 0 |  |
| `wp` | WhatsApp personales | Canal | 0 |  |
| `tel` | Teléfono fijo | Canal | 0 |  |
| `mail` | Correo (3 buzones + 1) | Canal | 0 |  |
| `most` | Mostrador | Canal | 0 |  |
| `sara` | Gestora de redes | Equipo | 1 |  |
| `cel` | Celular de mostrador | Equipo | 1 |  |
| `pcm` | PC de mostrador | Equipo | 1 |  |
| `cp` | Celulares personales | Equipo | 1 |  |
| `pcb` | PC de bodega | Equipo | 1 |  |
| `hc` | Hoja de cotizaciones | Registro | 2 |  |
| `hi` | Hoja de inventario | Registro | 2 |  |
| `cb` | Cuaderno de salidas | Registro | 2 |  |
| `hv` | Hoja de ventas y PQR | Registro | 2 |  |
| `sc` | Software contable | Sistema / copia | 3 |  |
| `disk` | Disco externo | Sistema / copia | 3 |  |
| `prov` | Copias del proveedor | Sistema / copia | 3 |  |

Conexiones:

| Desde | Hacia | Tipo de traspaso | Etiqueta |
|---|---|---|---|
| Instagram y Facebook | Gestora de redes | Automático |  |
| Gestora de redes | Celular de mostrador | Manual | pantallazo |
| Perfil de Google | Celular de mostrador | Automático | botón web→WA |
| WhatsApp Business | Celular de mostrador | Automático |  |
| WhatsApp personales | Celulares personales | Manual |  |
| Teléfono fijo | PC de mostrador | Manual | nota |
| Correo (3 buzones + 1) | PC de mostrador | Automático |  |
| Mostrador | PC de mostrador | Manual |  |
| Celular de mostrador | PC de mostrador | Automático |  |
| PC de mostrador | Hoja de cotizaciones | Manual | digitación |
| Celulares personales | Hoja de cotizaciones | Manual | cuando hay tiempo |
| PC de bodega | Hoja de inventario | Manual |  |
| Cuaderno de salidas | Hoja de inventario | Manual | fin del día |
| PC de mostrador | Hoja de inventario | Automático | consulta |
| Hoja de cotizaciones | Software contable | Manual | se refactura |
| Software contable | Hoja de ventas y PQR | Manual | se transcribe |
| Hoja de cotizaciones | Disco externo | Manual |  |
| Hoja de inventario | Disco externo | Manual |  |
| Software contable | Copias del proveedor | Automático |  |

## Herramientas de gestión (TEC-01)

| Herramienta | Uso | Quién la usa | Dónde vive | Observación |
|---|---|---|---|---|
| WhatsApp Business (app) | Atención y cotizaciones | Valentina, Andrés | Celular Android de mostrador + WhatsApp Web en PC de ventas | Una cuenta, un dispositivo. Sin respaldo de chats configurado. |
| WhatsApp personal | Pedidos de talleres y atención en domingo | Jhon Fredy, Valentina, Patricia | Celulares personales | Conversaciones con clientes fuera de los equipos de la empresa. |
| Hoja de cotizaciones 2026 | Registro de cotizaciones y resultado | Asesores, coordinadora | Hoja de cálculo en la nube, en la cuenta personal de la coordinadora | Todos editan. Se consolida los viernes. |
| Hoja de inventario 2026 | Existencias por SKU | Bodega, asesores | Hoja de cálculo en la nube, misma cuenta | Todos editan. Historial de versiones de 30 días. |
| Software contable y facturación electrónica | Facturas, cartera, pagos | Diana (administradora), Hernán (consulta) | Servicio en la nube de un proveedor local | Copias a cargo del proveedor. Sin conexión con las hojas. |
| Correo | Talleres, proveedores, facturas | Buzones de gerencia, ventas y contabilidad | Dominio propio (3 buzones) + 1 cuenta gratuita usada por bodega | El buzón de ventas lo comparten tres personas. |
| Instagram y Facebook | Publicaciones, pauta, mensajes directos | Sara (externa), Valentina | Cuentas de la plataforma | Acceso compartido entre dos personas con la misma contraseña. |
| Perfil de empresa en Google | Presencia local, reseñas, llamadas | Hernán | Cuenta de Google del gerente | Se revisa ocasionalmente. |

## Equipos (inventario de hardware)

| Equipo | Uso | Sistema operativo | Nota |
|---|---|---|---|
| PC de mostrador 1 | Ventas, WhatsApp Web, hojas | Sistema operativo vigente | Sesión compartida “ventas”. |
| PC de mostrador 2 | Consulta de inventario | Sistema operativo sin soporte del fabricante | Antivirus gratuito. |
| PC de administración | Contabilidad y facturación | Sistema operativo vigente | Disco externo de copias conectado de forma ocasional. |
| PC de bodega | Hoja de inventario | Sistema operativo sin soporte del fabricante | Lento; actualización pendiente (INC-05). |
| Portátil de gerencia | Correo, contabilidad, perfil de Google | Sistema operativo vigente | Sale del local con el gerente. |
| Celular de mostrador | WhatsApp Business | Android | Pantalla reparada en 2025; batería reemplazada tras INC-03. |
| Impresora térmica y láser | Facturas y guías | — | La factura impresa es la orden de alistamiento para bodega. |
| Lector de código de barras | Sin uso | — | Comprado en 2024; los productos no tienen códigos internos impresos. |

## Conectividad (red y energía)

| Ítem | Valor |
|---|---|
| Internet | Fibra de 300 Mbps, plan pyme, un solo proveedor |
| Respaldo de conexión | No hay. En cortes se usa el plan de datos de un celular |
| Red inalámbrica | Una sola red para empleados y clientes del mostrador |
| Equipo de red | Router entregado por el operador, configuración de fábrica |
| Energía | Sin UPS. Cortes eléctricos esporádicos en temporada de lluvias |

## Almacenamiento de información y copias de seguridad

| Información | Dónde está | Respaldo |
|---|---|---|
| Cotizaciones | Hoja en la nube (cuenta personal de la coordinadora) | Historial de versiones de la plataforma |
| Inventario | Hoja en la nube (misma cuenta) + cuaderno de bodega | Historial de versiones; copia manual en disco externo |
| Ventas y facturas | Software contable + hoja de ventas | A cargo del proveedor del software |
| Conversaciones con clientes | Celular de mostrador y celulares personales | Ninguno configurado |
| Cotizaciones en PDF | Escritorio del PC de mostrador 1 | Ninguno |
| Datos de clientes | Hoja de clientes, contactos de los celulares, software contable | Parcial |

### Registro de copias manuales en 2026

| Fecha | Tipo | Alcance | Responsable |
|---|---|---|---|
| 30 abr 2026 | Manual a disco externo | Hojas exportadas + carpeta de PDF | Diana Cardona |
| 18 jun 2026 | Manual a disco externo | Hojas exportadas | Diana Cardona |
| 14 ago 2026 | Manual a disco externo | Hojas exportadas (después de INC-02) | Diana Cardona |

No hay copia registrada entre el 14 de agosto y el cierre del trimestre (30 de septiembre).

## Accesos y permisos (según la práctica actual, no según una política escrita)

| Rol | Hoja de cotizaciones | Hoja de inventario | Software contable | Correo ventas | Redes sociales | WhatsApp Business |
|---|---|---|---|---|---|---|
| Gerente | Edición | Edición | Consulta | Sin acceso | Sin acceso | Sin acceso |
| Coordinadora comercial | Propietaria | Propietaria | Sin acceso | Compartido | Sin acceso | Ocasional |
| Asesores (3) | Edición | Edición | Sin acceso | Compartido | Sin acceso | Compartido |
| Bodega (2) | Sin acceso | Edición | Sin acceso | Sin acceso | Sin acceso | Sin acceso |
| Administración | Consulta | Consulta | Administradora | Sin acceso | Sin acceso | Sin acceso |
| Gestora de redes (externa) | Sin acceso | Sin acceso | Sin acceso | Sin acceso | Compartido | Sin acceso |

«Compartido»: varias personas usan la misma cuenta o contraseña. «Propietaria»: la cuenta en la nube que aloja el archivo pertenece a esa persona.

## Integración entre sistemas

| Desde | Hacia | Tipo | Cómo |
|---|---|---|---|
| Instagram | WhatsApp | manual | El cliente vuelve a escribir; a veces se envía un pantallazo |
| WhatsApp | Hoja de cotizaciones | manual | Digitación del asesor al final del día |
| Hoja de cotizaciones | Software contable | manual | Diana digita la factura a partir del mensaje o la nota |
| Software contable | Hoja de ventas | manual | Se transcribe la venta |
| Bodega (cuaderno) | Hoja de inventario | manual | Óscar pasa las salidas al final del día |
| Software contable | Proveedor del software | automático | Copias automáticas del servicio |

## Prácticas actuales de seguridad (TEC-03)

- **Cuentas y contraseñas.** El PC de mostrador usa una sesión compartida. Las contraseñas de redes se han compartido por WhatsApp.
- **Verificación en dos pasos.** No está activada en el correo ni en las redes sociales.
- **Permisos.** Todo el equipo comercial y de bodega puede editar las hojas de cotizaciones e inventario.
- **Datos personales.** La factura incluye un aviso de tratamiento de datos. La autorización de cada cliente no se registra de forma sistemática.
- **Dispositivos personales.** Conversaciones y listas de precios con clientes viven en celulares personales de asesores.
- **Capacitación.** No hay formación en seguridad. La alerta de INC-04 la detectó Diana por experiencia propia.
- **Antivirus y actualizaciones.** Antivirus gratuito en dos de los cuatro PC. Dos equipos con sistema operativo sin soporte.

## Incidentes operativos del trimestre (INC-01 a INC-05)

| Código | Fecha | Duración | Incidente | Impacto |
|---|---|---|---|---|
| INC-01 | 18 jul 2026 | 5 h | Corte de internet de 5 horas | Sin WhatsApp Web ni hojas en la nube. Las cotizaciones se hicieron por teléfono y se anotaron en papel; parte no se pasó a la hoja. |
| INC-02 | 14 ago 2026 | 1 día | Sobrescritura en la hoja de inventario | Dos personas editaron la misma zona a la vez. Se perdieron cambios de varias filas; se restauró una versión anterior y se rehicieron entradas. |
| INC-03 | 29 ago 2026 | 2 días | Falla del celular de mostrador | El equipo no encendió durante dos días. Los mensajes de esos días se atendieron desde celulares personales. |
| INC-04 | 11 sep 2026 | — | Correo sospechoso de “proveedor” | Un correo pidió cambiar la cuenta bancaria de pago de un proveedor. Diana lo verificó por teléfono y no se pagó. |
| INC-05 | 20 sep 2026 | 3 días | PC de bodega fuera de servicio | Actualización fallida. La hoja de inventario no se actualizó desde bodega durante tres días. |

Este diagnóstico describe la situación sin proponer herramientas. En el póster, describan la arquitectura que haría viable su propuesta, aunque no la construyan durante la jornada.

---

*Carsystem Repuestos S.A.S. · Centro de Inteligencia Empresarial · Expediente julio–septiembre 2026. Caso empresarial construido para los Bootcamps Estud-IA con fines educativos. La empresa, las personas, los clientes y los registros son ficticios.*
