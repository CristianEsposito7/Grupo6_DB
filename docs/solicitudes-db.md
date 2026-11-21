# Solicitudes y decisiones de base de datos

Actualizado: 2026-11-03. Las decisiones funcionales del usuario ya están incorporadas; solo permanecen pendientes los datos y las interfaces necesarios para la integración.

## Decisiones resueltas

- `RONDA.dia_sem`: asumir `CHAR(2)` y códigos de dos letras.
- Turnos: horas distintas; se permite cruce de medianoche.
- Habitación y cama: números mayores que cero. Número de vacación: puede ser cero.
- Unicidad: seguir el modelo, sin inventar claves adicionales.
- Médico: usar `fecha_ingreso`.
- Habitación: sector obligatorio; no existe la categoría de habitaciones sin sector.
- Internación: médico principal opcional; puede no tener comentarios.
- Comentarios: fecha/hora y autor corresponden al recorrido.
- Operaciones de escritura: autorizadas las necesarias para el plan de frontend. Esta autorización no traslada la implementación de transacciones, DDL, procedimientos ni triggers a la aplicación.
- Arquitectura: un contrato por operación separa las consultas de su consumo por el frontend.

## DB-01 — Conexión y catálogo desplegado (pendiente)

Facilitar servidor/instancia, puerto, base, esquema SQL, autenticación SQL o Windows y requisitos de cifrado/certificado. Las credenciales deben configurarse de forma local protegida y no incorporarse a estos documentos. Entregar datos de prueba del equipo y confirmar qué versión está desplegada.

Antes de conectar, contrastar las decisiones anteriores con el catálogo. El script inspeccionado todavía presenta diferencias con las reglas acordadas: `fecha_de_ingreso` frente a `fecha_ingreso` y restricciones de numeración/turnos. El sector ya es NOT NULL y `dia_sem` ya es CHAR(2) en la versión revisada. Su actualización restante corresponde al equipo; el adaptador no debe consultar silenciosamente nombres alternativos ni inventar claves. Ver [revisión del esquema](revision-esquema-hospital.md).

El acceso de lectura necesita permisos sobre las tablas consumidas y una comprobación `SELECT 1`. Las escrituras futuras necesitarán los permisos de las operaciones concretas. No asumir autenticación integrada automática en el controlador predeterminado de `mssql`.

## DB-02 — Disponibilidad de camas (integración pendiente)

Contrato acordado en [contratos-datos.md](contratos-datos.md): resumen por sector y detalle paginado. Conservar sectores con cero camas libres. La cama se identifica por habitación y número; cada habitación pertenece a un sector.

Leer disponibilidad desde `CAMA.estado_cama = 'Libre'`. Pendiente del equipo: garantizar y documentar su mantenimiento consistente. Si una consulta debe usar un procedimiento existente por requisito académico, proporcionar nombre, parámetros y salida; en caso contrario, se podrá implementar mediante SELECT parametrizado.

## DB-03 — Comentarios (implementado; falta prueba con instancia)

No hace falta confirmar nuevamente fecha y autor: se usan los del recorrido. Una internación existente sin comentarios devuelve una página vacía; una inexistente devuelve 404. El médico principal puede ser NULL y no determina el autor. `texto` se mantiene nullable de acuerdo con el esquema disponible.

El adaptador SQL implementa el contrato: busca la internación y paciente, obtiene médico principal opcional, cuenta y pagina comentarios usando las relaciones `REGISTRA → COMENTARIO → RECORRIDO → MEDICO → PERSONA`. Ordena por fecha y hora del recorrido e idComentario descendentes, y parametriza id/paginación. Pendiente: probarlo contra una instancia SQL Server real.

## DB-04 — Correspondencia física de las decisiones (pendiente de verificación)

El archivo actual ya refleja `dia_sem CHAR(2)` y sector obligatorio; falta confirmar esos cambios en la instancia. Siguen pendientes en el archivo `fecha_ingreso`, habitación/cama positivas y turnos de horas diferentes con cruce de medianoche permitido. La vacación 0 y la matrícula nullable de internación son válidas para la aplicación.

No son decisiones abiertas. Se registran como tareas de correspondencia con el esquema, sin modificar SQL desde este incremento. Quedan por definir formato y tamaño máximo de las fotografías, y verificar cómo se materializan las claves del modelo en el catálogo real.

## DB-05 — Escrituras necesarias para el frontend (autorizadas)

Ya no se solicita una autorización genérica ni confirmación por cada DML simple. Se podrán implementar las escrituras necesarias del plan con contratos de entrada/salida, validación, parámetros tipados y manejo de errores, conservando las claves del modelo.

La implementación sigue siendo incremental. Aún no hay formularios de escritura ni adaptadores de comandos. Las operaciones compuestas conservan la dependencia DB-06; no se simulará atomicidad encadenando consultas simples.

## DB-06 — Ingreso, egreso, asignación y traslado (pendiente)

Entregar las interfaces transaccionales del equipo: nombres y esquema de procedimientos, parámetros tipados, resultados y errores de negocio. Definir ocupación actual y liberación; `ASIGNADO_A` registra entradas, sin una salida explícita.

Contrato de ejemplo a acordar: `idInternacion`, habitación/cama destino y fecha/hora del traslado; salida confirmada o conflicto de disponibilidad. La única operación de DB debe resolver concurrencia, liberación anterior, asignación y estado de cama. Lo mismo aplica a paciente + internación cuando su alta deba ser atómica.

La aplicación no abrirá transacciones ni creará procedimientos para resolver esta dependencia.

## DB-07 — Guardias, auditoría e identidad (guardias implementadas; auditoría pendiente)

Se agregó `dbo.GenerarGuardiasMensuales` en `db/scripts/GenerarGuardiasMensuales.sql` y su verificación independiente en `db/scripts/ValidarGuardiasMensuales.sql`. El planificador crea las tres franjas diarias y asigna un médico por especialidad y franja, con habilitación, vacaciones, máximos mensuales, equidad heurística y prohibición de días consecutivos. Los supuestos y límites están en `docs/implementacion-asignacion-guardias.md`; el grupo debe confirmar que la cantidad exacta de médicos y los horarios sean los acordados.

No se crean rondas ni puntos de control: resolver la relación entre rondas recurrentes y turnos fechados sigue pendiente. El procedimiento debe probarse contra SQL Server real.

Para auditoría, entregar fuente consultable, campos, filtros, permisos y mecanismo verificable de identidad del usuario final. Falta definir autenticación y autorización de la aplicación antes de exponer datos clínicos en un despliegue real.
