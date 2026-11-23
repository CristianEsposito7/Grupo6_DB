# Solicitudes y decisiones de base de datos

## Integración vigente de aplicación y scripts SQL

Actualización: 2026-11-22. Ya funcionan la generación y consulta de guardias mensuales, ingreso, traslado, egreso y las consultas basadas en las vistas. Los procedimientos y los cinco índices se aplicaron a Hospital local. Las secciones anteriores a esta actualización que indican que estas operaciones siguen pendientes son antecedentes.

### Errores corregidos

| Archivo o componente | Inconsistencia encontrada | Corrección |
| --- | --- | --- |
| IngresarPaciente.sql | Buscaba dni y actualizaba estado, columnas ausentes del esquema | Usa nro_doc y estado_cama |
| IngresarPaciente.sql | Obtenía SCOPE_IDENTITY antes de insertar e intentaba escribir id_int explícitamente | Omite la columna IDENTITY y obtiene la identidad después del INSERT |
| IngresarPaciente.sql | Tipo de documento VARCHAR(3) y DNI BIGINT no coincidían con las claves | VARCHAR(10), nro_doc INT y matrícula principal opcional |
| TrasladarPaciente.sql y EgresarPaciente.sql | Subconsultas escalares sobre todo ASIGNADO_A fallaban cuando había varios traslados | TOP(1), ordenado por fecha_asignacion y hora_asignacion descendentes |
| Movimientos | Comprobación de actividad devolvía resultados intermedios y no coordinaba todas las sesiones | Resultado final único después del COMMIT y bloqueo transaccional compartido Hospital_Movimientos |
| Movimientos | Posibles altas duplicadas de internación y médico principal inválido | Validación de paciente activo, una internación abierta y médico activo distinto del paciente |
| Traslados | Dos asignaciones en el mismo segundo colisionan con la PK | Conflicto explícito sin inventar fechas futuras; se puede reintentar después de un segundo |
| Egreso | Dependía de tener cama y de una única asignación | Libera la última cama; permite cerrar sin cama; comprueba las fechas de la historia |
| Índice filtrado | QUOTED_IDENTIFIER y otras opciones SET incorrectas impiden escribir en tablas indexadas | Opciones incluidas en instalación, procedimientos y ensayos |
| GenerarGuardiasMensuales.sql | El bloqueo por mes permitía generar meses adyacentes sin ver las guardias aún no confirmadas del otro | Bloqueo compartido Hospital_Guardias para serializar las generaciones |
| Instancia local | Faltaba PERSONA.activo, requerido por vistas y generador | Migración aditiva compatibilidad_app.sql; existentes quedan activos, como el DEFAULT del DDL |
| Consulta de paciente | Reimplementaba las relaciones sin consumir los objetos entregados | Usa PacienteParticular y VistaDetalleInternacionesPaciente; listado usa VistaPacientes |
| Disponibilidad | INNER JOIN omitía sectores sin camas libres | LEFT JOIN desde SECTOR y COUNT de camas libres |

Las transacciones de estos flujos son internas a los procedimientos. La aplicación no inicia transacciones ni replica el algoritmo de planificación. El ingreso exige un paciente previamente cargado; no se agregó un ABM de pacientes ni de médicos a este incremento.

### Diferencias y decisiones que permanecen

- Hay dos DDL principales con diferencias en nulabilidad y cascadas: db/CREATE DATABASE Hospital;.sql y db/scripts/CREATE DATABASE Hospital;.sql. No se ejecutaron ninguno de ellos ni seeds sobre la instancia existente.
- El DDL de db/ conserva RONDA.dia_sem CHAR(1), aunque los códigos tienen dos letras. El DDL de scripts y la instancia local tienen CHAR(2). El sector también es nullable en el DDL de db/, pero obligatorio en scripts y en la instancia.
- Los DDL permiten habitación cero y no aseguran cama positiva. La aplicación y los procedimientos nuevos exigen habitación/cama desde 1.
- El CHECK de TURNO permite horas iguales y rechaza el cruce de medianoche. La regla general del frontend permite el cruce y rechaza horas iguales. El generador usa exclusivamente sus tres franjas fijas y rechaza calendarios ajenos a ellas; no se modificó el CHECK global.
- La columna física del médico continúa siendo fecha_de_ingreso; la documentación anterior propone fecha_ingreso. No se renombró el esquema.
- La generación cubre exactamente un médico por especialidad y franja. No crea rondas ni recorridos. El algoritmo es heurístico: el error 51011 indica que no encontró una distribución, no demuestra imposibilidad matemática ni equidad óptima.
- ValidarGuardiasMensuales.sql sigue siendo un ensayo manual con año y mes al inicio (2027/1 por defecto); no valida automáticamente el mes elegido en la pantalla.
- La auditoría ya está instalada: auditoria_guardias.sql es reejecutable, detecta cambios NULL ↔ valor en max_guardias y toma el usuario web de SESSION_CONTEXT. La aplicación lo fija desde la sesión firmada y lo limpia en el mismo batch SQL. Sin contexto web se registra el login SQL.
- La migración de activo no instala los triggers de baja lógica de los DDL; la auditoría de guardias está activa, pero eso no habilita las bajas históricas de PERSONA.
- Los bloqueos coordinan las llamadas a los procedimientos; escritores externos que actualicen directamente camas o asignaciones deben respetar el mismo contrato. La revisión de datos actuales no encontró internaciones abiertas duplicadas por paciente, camas actuales compartidas ni camas libres con ocupante.

### Instalación y verificación

Desde app, con PowerShell y sqlcmd instalado:

```powershell
npm.cmd run db:aplicar
npm.cmd run db:verificar
npm.cmd test
npm.cmd run lint
npm.cmd run build
npm.cmd run test:sql
npm.cmd run test:operaciones
```

El instalador utiliza app/.local/database.json, exige base Hospital y no expone contraseñas en argumentos. Aplica una lista explícita de objetos, incluidos usuarios, sus seeds idempotentes y auditoría; no ejecuta CREATE DATABASE, el seed hospitalario ni mediciones. Se puede reejecutar. Los pasos confirmados permanecen si un paso posterior falla; corregir el error y repetir.

test:sql requiere Hospital local y prueba con fixtures dentro de transacciones que se revierten: ingreso, dos traslados, egreso, vistas, febrero bisiesto de 29 días, cobertura sin duplicar días ni usar días consecutivos y reemplazo mensual. test:operaciones levanta un servidor temporal y comprueba HTTP, permisos, origen, vistas, función y movimientos completos. Crea y elimina solamente sus registros sintéticos; el ensayo HTTP de escritura requiere no tener triggers de historial en PERSONA. Las secuencias IDENTITY pueden avanzar aun con rollback.

Resultado verificado: 26 pruebas unitarias, compilación, ensayos SQL y ensayo HTTP de login/auditoría correctos. Se probó la autoría de dos usuarios web reales compartiendo una única conexión, generación/reemplazo y limpieza del contexto ante errores. Los ensayos de auditoría revierten sus cambios y eliminan las cuentas temporales. No se atribuye una mejora de rendimiento sin una medición comparativa. La revisión visual previa con Browser no pudo ejecutarse porque la herramienta no inició; las páginas se comprobaron por HTTP.

La carpeta views se trasladó a db/scripts/views. Sus vistas de guardias, comentarios y auditoría están instaladas; las dos primeras se consumen desde la aplicación. Se corrigió la relación de comentarios a través de REGISTRA y se incorporó la especialidad a la vista de guardias. La auditoría usa AUDITORIA_GUARDIAS y se eliminó log_auditoria_guardias.sql; su vista conserva eventos aunque ya no exista el médico o turno original.


## Antecedentes de solicitudes anteriores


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

## DB-07 — Guardias, auditoría e identidad

Se agregó `dbo.GenerarGuardiasMensuales` en `db/scripts/GenerarGuardiasMensuales.sql` y su verificación independiente en `db/scripts/ValidarGuardiasMensuales.sql`. El planificador crea las tres franjas diarias y asigna un médico por especialidad y franja, con habilitación, vacaciones, máximos mensuales, equidad heurística y prohibición de días consecutivos. Los supuestos y límites están en `docs/implementacion-asignacion-guardias.md`; el grupo debe confirmar que la cantidad exacta de médicos y los horarios sean los acordados.

No se crean rondas ni puntos de control: resolver la relación entre rondas recurrentes y turnos fechados sigue pendiente. El procedimiento debe probarse contra SQL Server real.

La fuente de auditoría es AUDITORIA_GUARDIAS y la consulta disponible es db/scripts/views/auditoria/query_auditoria_guardias.sql. El login consulta USUARIO y las escrituras toman el username de la sesión firmada, mediante contexto de sesión SQL establecido y limpiado en la misma conexión. La auditoría y sus consultas permanecen en SQL, sin pantalla nueva.
