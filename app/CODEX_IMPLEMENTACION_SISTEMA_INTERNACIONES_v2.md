# Instrucciones para Codex — Aplicación web del Sistema de Internaciones

> **Objetivo:** implementar exclusivamente la aplicación Next.js y su acceso a SQL Server mediante **SQL embebido en el código del servidor** para consultas y operaciones de negocio autorizadas. **El equipo de estudiantes implementará y mantendrá la base de datos**, incluidas tablas, restricciones, datos de prueba, migraciones, transacciones, stored procedures, funciones y triggers.
>
> **Referencias académicas:** `G6_ Diseño de Base de Datos.pdf` y `TP B-2026 2c- UNMdP - BDyDBD.pdf`. Este archivo guía al agente; ante discrepancias, prevalecen el esquema SQL real y las decisiones explícitas del equipo. No inventar detalles ausentes.

## 1. Límites estrictos de responsabilidad

### Codex SÍ debe

1. Inspeccionar el repositorio y comprender las interfaces de la base de datos ya existentes.
2. Desarrollar frontend, backend de Next.js, validación de entrada, servicios/repositorios de datos y pruebas de aplicación.
3. Escribir **consultas SQL embebidas parametrizadas** (`SELECT`, y `INSERT`/`UPDATE`/`DELETE` cuando el equipo habilite explícitamente esas operaciones) **en archivos TypeScript del lado servidor**, nunca en el navegador.
4. Consumir procedimientos almacenados existentes cuando el equipo indique que una operación debe realizarse a través de ellos. Una invocación `EXEC` o `request.execute(...)` desde TypeScript está permitida; **crear o modificar el procedimiento no lo está**.
5. Implementar páginas para consultar datos, formularios para operaciones autorizadas, mensajes de validación y manejo de errores.
6. Documentar las consultas usadas, parámetros, dependencias de esquema y supuestos sin cambiar la base.
7. Solicitar al equipo las definiciones faltantes y detener únicamente la funcionalidad bloqueada, pudiendo continuar con otras independientes.

### Codex NO debe

- Crear, alterar ni eliminar tablas, columnas, índices, claves, constraints, vistas, funciones, triggers o stored procedures.
- Crear o ejecutar migraciones, archivos DDL, scripts de seed o modificaciones estructurales bajo `db/`.
- Implementar **transacciones** desde la aplicación (`BEGIN TRANSACTION`, `COMMIT`, `ROLLBACK`, `sql.Transaction`, etc.). La lógica transaccional es responsabilidad del equipo y deberá exponerse mediante procedimientos u otras interfaces acordadas.
- Implementar el algoritmo SQL de asignación mensual de guardias, la auditoría en la base ni las reglas de integridad en SQL Server.
- Simular que una operación compuesta es atómica mediante varias consultas independientes. Si no existe una interfaz transaccional provista por el equipo, dejar la acción pendiente y documentar el bloqueo.
- Cambiar el modelo relacional para facilitar la interfaz, inferir nombres físicos de columnas no verificados o ejecutar SQL destructivo.
- Exponer credenciales, concatenar parámetros del usuario en SQL o aceptar SQL arbitrario desde el cliente.

**Regla de colaboración:** `db/` pertenece al equipo de base de datos. Codex puede leerlo, pero no modificarlo. Cualquier solicitud de cambio se documentará en `docs/solicitudes-db.md` con motivo, interfaz requerida y ejemplos de entrada/salida.

## 2. Arquitectura y acceso a datos

- **Frontend:** Next.js con App Router y TypeScript, respetando las dependencias y estilos existentes.
- **Backend:** Route Handlers y/o Server Actions de Next.js; acceso a SQL Server únicamente desde código de servidor.
- **SQL embebido:** consultas T-SQL parametrizadas con la librería `mssql` (o la ya instalada). Centralizar la conexión y agrupar consultas por dominio en repositorios o servicios TypeScript.
- **Procedimientos existentes:** consumirlos cuando la operación necesite transacciones, auditoría o lógica SQL que el equipo haya encapsulado, o cuando así lo disponga el grupo.
- **Seguridad:** validar entradas, usar parámetros tipados, proteger secretos en `.env.local`, no devolver errores SQL crudos y evitar mostrar datos sensibles innecesarios.
- **Autenticación:** verificar si la instancia utiliza credenciales SQL o autenticación integrada; no asumir que `tedious` admite autenticación Windows integrada de forma automática.
- **Errores:** diferenciar validación (400), no encontrado (404), conflicto (409), error de servidor (500) y acceso no autorizado (401/403 cuando exista autenticación).
- **Consistencia:** confiar en constraints y operaciones transaccionales provistas por el equipo; manejar sus errores sin duplicar reglas de integridad como única protección en frontend.

### Ejemplo de SQL embebido permitido

```ts
// Ejemplo orientativo: ajustar nombres y tipos al esquema real.
const result = await pool.request()
  .input('idSector', sql.Int, idSector)
  .query(`
    SELECT h.nro_habitacion, c.nro_cama
    FROM HABITACION AS h
    JOIN CAMA AS c ON c.nro_habitacion = h.nro_habitacion
    WHERE h.id_sector = @idSector AND c.estado_cama = 'Libre'
    ORDER BY h.nro_habitacion, c.nro_cama
  `);
```

No enviar SQL desde componentes React cliente; el cliente envía datos a endpoints y el servidor ejecuta consultas conocidas. El ejemplo no implica que esas tablas estén implementadas ni que sus nombres físicos coincidan exactamente.

## 3. Modelo relacional de referencia (18 relaciones)

**Modelo de referencia para entender el dominio, no una orden de crear tablas.** Los scripts y el catálogo real de SQL Server entregados por el grupo determinan los nombres físicos y tipos efectivos. No alterar relaciones, claves ni restricciones.

```text
PERSONA(tipo_doc, nro_doc, apellido, nombre_persona, es_paciente)
PACIENTE(tipo_doc, nro_doc, fecha_nacimiento, sexo)
MEDICO(matricula, cuil_cuit, foto, max_guardias, fecha_ingreso, tipo_doc, nro_doc)
INTERNACION(id_int, fecha_inicio_int, fecha_fin_int, tipo_doc, nro_doc, matricula)
ASIGNADO_A(id_int, nro_cama, nro_habitacion, fecha_asignacion, hora_asignacion)
SECTOR(id_sector, nombre_sector)
HABITACION(nro_habitacion, piso, orientacion, id_sector)
CAMA(nro_habitacion, nro_cama, estado_cama)
SE_ESPECIALIZA(matricula, id_especialidad, hace_guardia)
PERIODO_DE_VACACIONES(matricula, nro_vacacion, fecha_inicio_vac, fecha_fin_vac)
ESPECIALIDAD(id_especialidad, nombre_especialidad, descripcion_especialidad)
HACE_GUARDIA_EN(matricula, id_especialidad, id_turno)
TURNO(id_turno, fecha_turno, hora_inicio_turno, hora_fin_turno)
RECORRIDO(id_recorrido, fecha_recorrido, hora_recorrido, cod_ronda, matricula, id_especialidad)
RONDA(cod_ronda, id_turno, dia_sem)
ES_PUNTO_DE_CONTROL_DE(cod_ronda, nro_habitacion)
COMENTARIO(id_coment, texto)
REGISTRA(id_coment, id_int, id_recorrido)
```

### Claves y relaciones principales

- `PERSONA`: PK `(tipo_doc, nro_doc)`.
- `PACIENTE`: PK/FK `(tipo_doc, nro_doc)` → `PERSONA`.
- `MEDICO`: PK `matricula`; FK `(tipo_doc, nro_doc)` → `PERSONA`; claves candidatas indicadas: matrícula, documento compuesto y CUIL/CUIT.
- `INTERNACION`: PK `id_int`; FK paciente `(tipo_doc, nro_doc)` y FK médico `matricula`.
- `ASIGNADO_A`: PK `(id_int, fecha_asignacion, hora_asignacion)`; FK `id_int` y FK cama `(nro_habitacion, nro_cama)`; el documento indica otra clave candidata `(fecha_asignacion, hora_asignacion, nro_habitacion, nro_cama)`.
- `SECTOR`: PK `id_sector`; `HABITACION`: PK `nro_habitacion`, FK `id_sector`; `CAMA`: PK `(nro_habitacion, nro_cama)`.
- `ESPECIALIDAD`: PK `id_especialidad`; `SE_ESPECIALIZA`: PK/FK `(matricula, id_especialidad)`, atributo `hace_guardia`.
- `PERIODO_DE_VACACIONES`: PK `(matricula, nro_vacacion)`, FK médico.
- `TURNO`: PK `id_turno`; `HACE_GUARDIA_EN`: PK `(matricula, id_turno, id_especialidad)`, FK compuesto a `SE_ESPECIALIZA` y FK a `TURNO`.
- `RONDA`: PK `cod_ronda`, FK `id_turno`; `ES_PUNTO_DE_CONTROL_DE`: PK `(cod_ronda, nro_habitacion)`.
- `RECORRIDO`: PK `id_recorrido`; FK ronda `cod_ronda` y FK `(matricula, id_especialidad)` a `SE_ESPECIALIZA`.
- `COMENTARIO`: PK `id_coment`; `REGISTRA`: PK `(id_int, id_coment)`, FKs a `COMENTARIO`, `INTERNACION` y `RECORRIDO`; verificar las claves candidatas adicionales del documento.

### Restricciones declaradas en el informe

- `PERSONA.es_paciente`: booleano; `PACIENTE.sexo`: `M` o `F`.
- `HABITACION.piso >= 0`; orientación `E`, `O`, `N` o `S`.
- `CAMA.nro_cama >= 1`; estado `Libre` u `Ocupada`.
- `INTERNACION.fecha_fin_int` nullable y, cuando exista, no anterior a `fecha_inicio_int`.
- `PERIODO_DE_VACACIONES.nro_vacacion > 0` y `fecha_inicio_vac < fecha_fin_vac`.
- `SE_ESPECIALIZA.hace_guardia`: booleano.
- `TURNO.hora_inicio_turno < hora_fin_turno` (según el informe; discutir turnos que crucen medianoche).
- `RONDA.dia_sem`: `L`, `M`, `m`, `J`, `V`, `S`, `D` (respetar distinción de mayúsculas/minúsculas o acordar codificación alternativa).
- No asignar como médico principal de una internación al propio paciente si también es médico.
- Una habitación no se repite dentro de una misma ronda; las habitaciones vacías se saltean en los recorridos.
- Un médico no puede hacer guardias dos días consecutivos.
- La fecha/hora del recorrido no puede estar en el futuro.
- Debe haber al menos un médico disponible por especialidad en una guardia.
- Existen exactamente tres turnos diarios de guardia por especialidad.
- La fecha/hora de asignación de cama debe estar comprendida en el período de internación (hasta el momento actual cuando sigue abierta).

**Hipótesis académicas del informe:** numeración positiva de habitación, centena asociada al piso; no existen pacientes sin al menos una internación registrada; un médico puede tener cero o más especialidades. Algunas son difíciles de imponer con FKs simples: documentar estrategia de cumplimiento y no ocultar excepciones.

## 4. Requerimientos funcionales

### A. Personas, pacientes y médicos

- Consultar y gestionar personas, pacientes y médicos conservando la relación entre entidades.
- Registrar documento, nombres, apellidos, sexo, fecha de nacimiento, matrícula, foto, CUIL/CUIT, ingreso y máximo de guardias.
- Permitir que un médico también sea paciente sin duplicar la identidad en `PERSONA`.
- Tratar la fotografía como dato binario; el enunciado menciona `image`, tipo obsoleto en SQL Server. No reemplazarlo por `VARBINARY(MAX)` sin documentar y acordar el cambio si el esquema ya lo utiliza.

### B. Infraestructura e internaciones

- Administrar sectores, habitaciones y camas; identificar cada cama por `(nro_habitacion, nro_cama)`; admitir numeración discontinua.
- Listar **cantidad** y **detalle** de camas libres por sector mediante consultas SQL embebidas de solo lectura (o invocando procedimientos ya disponibles, únicamente si el equipo lo solicita).
- Registrar internaciones con paciente, médico principal, inicio y fin opcional.
- Registrar asignaciones de cama con fecha/hora; admitir retorno a la misma cama durante una internación.
- Consultar el historial de asignaciones y permitir finalizar internaciones.
- Para traslados de cama, construir la interfaz y el acceso a datos solo cuando el equipo defina y entregue la operación SQL correspondiente; no implementar transacciones ni lógica de ocupación por cuenta propia.

### C. Rondas, recorridos y comentarios

- Definir rondas por día de semana y turno; asociar habitaciones sin repeticiones.
- Registrar recorridos de un médico en fecha/hora determinada, asociados a una ronda y especialidad.
- Registrar comentarios de recorrido vinculados con internación mediante `COMENTARIO` y `REGISTRA`.
- Emitir listado de comentarios por internación con fecha y nombre del médico que los realizó.

### D. Guardias y auditoría

- Gestionar especialidades médicas, voluntad de realizar guardias, máximo mensual y vacaciones.
- Considerar tres turnos diarios por especialidad, evitar días consecutivos, vacaciones y exceso de guardias; buscar reparto equitativo.
- Generar una **propuesta** mensual de cobertura. No asumir que el modelo actual contiene una tabla de propuestas persistidas: `HACE_GUARDIA_EN` representa asignaciones por turno, pero falta definir el flujo de planificación y confirmación.
- Mostrar y consultar la auditoría si el equipo provee las tablas o interfaces SQL correspondientes. No crear tablas ni triggers de auditoría.

## 5. Consultas embebidas y operaciones a integrar

| ID | Funcionalidad de la aplicación | Responsabilidad de Codex | Responsabilidad del equipo DB |
| --- | --- | --- | --- |
| Q-01 | Cantidad de camas libres por sector | Consulta `SELECT` agrupada y página/API de resultados | Definir esquema, estados y restricciones |
| Q-02 | Detalle de camas libres por sector | Consulta `SELECT` con filtros y página/API | Mantener consistencia del estado de cama |
| Q-03 | Comentarios de una internación | Consulta `SELECT` con joins a internación, comentario, recorrido y médico | Definir claves y garantizar integridad |
| Q-04 | Listados y búsquedas de entidades | SQL embebido parametrizado, paginación y filtros | Tablas, claves, índices y datos |
| OP-01 | Altas/cambios/bajas simples | Formularios y SQL embebido DML **solo si el equipo autoriza la operación como simple** | Constraints, reglas y autorización de operación |
| OP-02 | Traslado, ingreso/egreso u operación compuesta | Formulario/API que invoque la interfaz SQL que el equipo entregue | Transacción, atomicidad y reglas de ocupación |
| OP-03 | Propuesta de guardias mensual | Pantalla de parámetros y presentación de resultados; invocar interfaz acordada | Algoritmo, procedimientos, transacciones y reglas de asignación |
| Q-05 | Auditoría de guardias | Consulta y pantalla de registros existentes | Tablas de auditoría, triggers y captura de identidad |

**Prioridad de SQL embebido:** implementar Q-01, Q-02 y Q-03 con `SELECT` parametrizados cuando las tablas estén disponibles. Si el equipo exige consumir un stored procedure para alguna consulta académica, sustituir la consulta embebida por su invocación; **no crear el SP**. El requisito académico de stored procedures/triggers se cumple en el trabajo del equipo, no en el código del agente.

**Operaciones compuestas:** nunca dividir una transacción de negocio en varias llamadas HTTP o consultas independientes desde Codex. La aplicación enviará una única solicitud a la interfaz transaccional definida por el equipo y mostrará su resultado.

## 6. Riesgos, inconsistencias y decisiones abiertas: no resolver silenciosamente

1. **`TURNO` y `RONDA`:** `TURNO` tiene `fecha_turno` y horas, pero `RONDA` refiere a un turno recurrente por día de semana. Definir si se separa turno horario de instancia fechada; requerirá aprobación por ser cambio de modelo.
2. **Tres turnos por especialidad y día:** el esquema no define explícitamente el catálogo de tres franjas por día/especialidad ni su generación automática. Verificar cómo se modelará y controlará.
3. **Guardias mensuales:** no está definido el algoritmo de equidad, cantidad exacta de médicos por guardia, prioridades ni cómo actuar ante cobertura imposible.
4. **Ocupación de camas:** `CAMA.estado_cama` es un dato de estado y `ASIGNADO_A` solo registra entrada. Definir salida de cama, ocupación actual, traslados y prevención de doble ocupación antes de escribir consultas que infieran estado desde el último registro.
5. **Pacientes sin internación:** el informe los prohíbe; decidir si el alta de paciente e internación será atómica y cómo se realizará el mantenimiento.
6. **Relaciones de participación obligatoria:** el informe expresa condiciones inversas como `MEDICO` ↔ `SE_ESPECIALIZA`, `INTERNACION` ↔ `REGISTRA`, `RECORRIDO` ↔ `REGISTRA`, y `HABITACION` ↔ puntos de control. Pueden entrar en tensión con cardinalidades opcionales o con altas progresivas; no imponerlas sin validar interpretación.
7. **Fechas de recorridos:** el informe contiene formulaciones `fecha < actual` y `fecha/hora <= momento actual`; definir la regla temporal exacta.
8. **Fotografía:** tipo `image` indicado en enunciado versus `VARBINARY(MAX)` recomendado en SQL Server moderno.
9. **Colaciones:** código `M` (martes) y `m` (miércoles) requiere distinguir mayúsculas/minúsculas; verificar colación de SQL Server.
10. **Autenticación y auditoría:** definir identidad del usuario final y cómo propagarla de Next.js a SQL Server de manera verificable, especialmente si la aplicación usa una cuenta SQL compartida.
11. **Disponibilidad histórica:** verificar si `estado_cama` se mantiene mediante procedimientos/triggers y cómo se evita inconsistencia con asignaciones.
12. **Datos y scripts existentes:** verificar si hay diferencias entre el PDF y el SQL implementado. Documentar cada diferencia antes de corregirla.

## 7. API y páginas sugeridas (no crear hasta revisar el repositorio)

| Área | Ruta UI propuesta | API sugerida |
| --- | --- | --- |
| Pacientes | `/pacientes` | `/api/pacientes` |
| Médicos | `/medicos` | `/api/medicos` |
| Habitaciones/camas | `/habitaciones` | `/api/habitaciones`, `/api/camas` |
| Internaciones | `/internaciones` | `/api/internaciones` |
| Rondas | `/rondas` | `/api/rondas` |
| Recorridos | `/recorridos` | `/api/recorridos` |
| Guardias | `/guardias` | `/api/guardias` |
| Auditoría | `/auditoria` | `/api/auditoria` |

Usar nombres de rutas coherentes con el proyecto existente. Para ABM, validar claves compuestas, restricciones FK y conflictos. No exponer SQL arbitrario al cliente. La autorización para datos clínicos y auditoría deberá definirse antes de un despliegue real; este es un proyecto académico, no un sistema listo para producción hospitalaria.

## 8. Plan de trabajo para Codex

### Fase 0 — Diagnóstico (ejecutar primero)

1. Inspeccionar `app/`, `db/`, `package.json`, configuración, `git status` y convenciones existentes, **sin modificar `db/` ni ejecutar cambios SQL**.
2. Identificar tablas y procedimientos disponibles, conexiones existentes y diferencias entre el modelo académico y el esquema implementado.
3. Crear `docs/estado-implementacion-app.md`, `docs/solicitudes-db.md` y `docs/plan-frontend-backend.md`.
4. Identificar qué consultas embebidas pueden implementarse inmediatamente y cuáles requieren una definición del equipo.
5. Proponer un primer incremento pequeño y **detenerse para confirmación**.

### Fase 1 — Infraestructura Next.js y conexión

- Configurar conexión reutilizable a SQL Server, variables de entorno y validaciones de configuración.
- Crear organización de repositorios TypeScript, API y manejo centralizado de errores.
- Incorporar endpoint de diagnóstico no sensible y pruebas de conectividad, sin DDL.
- No crear tablas, procedimientos ni datos de prueba.

### Fase 2 — Consultas de solo lectura

- Implementar Q-01, Q-02 y Q-03 con SQL embebido parametrizado y joins basados en el esquema verificado.
- Desarrollar páginas de disponibilidad de camas y comentarios por internación.
- Añadir pruebas para filtros, resultados vacíos, claves inexistentes y errores de conexión.

### Fase 3 — Navegación y ABM simples

- Construir vistas de pacientes, médicos, sectores, habitaciones, camas, internaciones, rondas y recorridos por incrementos.
- Implementar `SELECT` y, cuando estén expresamente autorizados, `INSERT`/`UPDATE`/`DELETE` simples con validación y manejo de conflictos.
- No encadenar operaciones dependientes sin interfaz transaccional provista por el equipo.

### Fase 4 — Integración con operaciones del equipo

- Conectar formularios a los procedimientos o interfaces que entregue el equipo para operaciones compuestas.
- Incorporar consultas y visualización de guardias, vacaciones, especialidades y auditoría.
- Si no existe la interfaz SQL requerida, dejar la acción deshabilitada con una dependencia documentada; no improvisar implementación en base de datos.

### Fase 5 — Pruebas y entrega de aplicación

- Ejecutar lint, build y pruebas disponibles; verificar APIs contra datos de prueba suministrados por el equipo.
- Documentar rutas, consultas SQL embebidas, parámetros, dependencias de base, configuración y casos de prueba.
- Informar operaciones no disponibles y procedimientos pendientes del equipo, sin afirmar que están implementados.

## 9. Criterios de aceptación

- Ningún archivo dentro de `db/` es creado ni modificado por Codex.
- Ningún DDL, migración, trigger, stored procedure o transacción es implementado por Codex.
- Las consultas SQL embebidas están exclusivamente en código servidor y son parametrizadas.
- Las consultas reflejan nombres y relaciones comprobados del esquema real.
- Las páginas de consulta muestran resultados correctos y gestionan casos vacíos y errores.
- Las operaciones simples autorizadas manejan validación y conflictos; las compuestas delegan la atomicidad a interfaces del equipo.
- Los endpoints no exponen secretos, SQL arbitrario ni trazas sensibles.
- El proyecto compila y las pruebas ejecutables pasan; las pruebas no realizadas quedan explícitamente indicadas.
- Cada fase finaliza con lista de cambios, pruebas y dependencias pendientes del equipo.

## 10. Primera instrucción para Codex

**Ejecutá exclusivamente la Fase 0.** Inspeccioná el repositorio y determiná qué puede implementar la aplicación utilizando consultas SQL embebidas, sin alterar la base. Creá los documentos de diagnóstico indicados. No modifiques `db/`, no implementes transacciones, stored procedures, triggers ni migraciones. Entregá hallazgos, bloqueos y propuesta del primer incremento de Next.js y esperá autorización.
