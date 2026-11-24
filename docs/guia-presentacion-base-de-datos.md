# Guía para presentar la integración con la base de datos

El proyecto utiliza Next.js para la aplicación y SQL Server para almacenar los datos de Hospital. Las lecturas se resuelven con SQL embebido, vistas y una función; las operaciones de negocio se ejecutan mediante procedimientos almacenados. Los triggers registran automáticamente la auditoría.

## 1 Conexión a la base de datos

El recorrido de una solicitud es:

**Pantalla → API de Next.js → servicio o repositorio → pool de conexiones → SQL Server.**

1. En `/configuracion` se indican servidor, instancia o puerto, base de datos, autenticación y opciones de cifrado. [atenderConexion](../app/lib/server/connection.ts#L8) valida y guarda esos datos.
2. La configuración queda en `app/.local/database.json`, un archivo local excluido de Git. La contraseña SQL no se devuelve al navegador. Referencias: [almacén compartido](../app/lib/server/almacen-conexion.ts) y [lectura y escritura del archivo](../app/lib/connection/storage.ts#L7).
3. [crearPoolSql](../app/lib/server/sql-pool-factory.ts#L13) prepara el controlador: `mssql` para autenticación SQL, o `mssql/msnodesqlv8` con ODBC Driver 18 para autenticación integrada de Windows. En Windows se usa la identidad del proceso que ejecuta la aplicación.
4. [obtenerPool](../app/lib/server/pool.ts#L14) conecta al realizar la primera consulta y reutiliza el pool, con un máximo de diez conexiones. Al cambiar la configuración se reinicia para usar el destino nuevo.

El botón de prueba abre una conexión temporal, ejecuta `SELECT 1 AS conexion_correcta` y la cierra: [probarConexionSql](../app/lib/server/sql-connection.ts#L6).

**La cuenta de conexión SQL y el usuario web cumplen funciones diferentes:** la primera permite acceder al servidor; el login web consulta `USUARIO` y verifica la contraseña con bcrypt. Véase [verificarCredenciales](../app/lib/server/auth.ts#L72).

## 2 Consultas realizadas por la aplicación

- **SQL embebido:** sentencias escritas dentro de archivos TypeScript del servidor.
- **Vista:** un `SELECT` guardado en SQL Server que se consulta como una tabla.
- **Procedimiento almacenado:** una operación guardada en SQL Server que se invoca con `EXEC` y parámetros.
- **Script SQL:** el archivo que crea o actualiza esos objetos. Se ejecuta durante la instalación; la aplicación utiliza después el objeto instalado.

Estas categorías se combinan: un `SELECT` embebido puede consultar una vista.

| Operación | Cómo se resuelve | Referencia en la aplicación |
| --- | --- | --- |
| Login | SQL embebido sobre `USUARIO` y `PERSONA`; comprueba cuentas activas y recupera el hash bcrypt | [CONSULTA y buscarUsuario](../app/lib/server/auth.ts#L36) |
| Médico por matrícula | SQL embebido parametrizado sobre la vista `vw_medicos` | [consultarMedico](../app/lib/server/hospital-sql.ts) |
| Disponibilidad por sector | SQL embebido con `LEFT JOIN` y `COUNT`; incluye sectores con cero camas libres | [consultarDisponibilidad](../app/lib/server/hospital-sql.ts#L57) |
| Detalle de camas libres | Primero consulta el sector con SQL embebido; después ejecuta `detalle_camas_disponibles`. Filtra por sector y pagina el resultado en TypeScript | [consultarCamasLibres](../app/lib/server/hospital-sql.ts#L133) |
| Paciente por documento | SQL embebido sobre la función `PacienteParticular` y la vista `VistaDetalleInternacionesPaciente` | [consultarPaciente](../app/lib/server/hospital-sql.ts#L78) |
| Listado de pacientes | SQL embebido que consulta `VistaPacientes` | [pacientes](../app/lib/operaciones/repositorio.ts#L35) |
| Listado e historial de internaciones | Consulta `VistaDetalleInternacionesPaciente` y agrega la última cama desde `ASIGNADO_A`, mediante `OUTER APPLY` | [internaciones](../app/lib/operaciones/repositorio.ts#L45) |
| Comentarios de internación | Primero verifica la internación con SQL embebido; después cuenta y pagina comentarios desde `vw_comentarios_visitas_medicas` | [consultarComentarios](../app/lib/server/hospital-sql.ts#L177) |
| Guardias de un mes | Consulta `vw_guardias` con SQL embebido; el resumen por médico y especialidad se calcula en TypeScript | [guardias](../app/lib/operaciones/repositorio.ts#L62) |
| Generar o reemplazar guardias | Ejecuta `GenerarGuardiasMensuales`; el procedimiento devuelve detalle y resumen | [generar](../app/lib/operaciones/repositorio.ts#L79) |
| Ingreso, traslado y egreso | Ejecuta `IngresarPaciente`, `TrasladarPaciente` o `EgresarPaciente` | [métodos de movimientos](../app/lib/operaciones/repositorio.ts#L85) |

Los valores ingresados se vinculan como parámetros mediante `.input(...)`; no se insertan en el texto SQL. [operaciones.ts](../app/lib/server/operaciones.ts#L13) ejecuta las consultas y traduce los resultados al contrato que consume el frontend.

**Definiciones de las vistas y la función:**

- [Pacientes.sql](../db/view/Pacientes.sql): crea `VistaPacientes` y `VistaDetalleInternacionesPaciente`.
- [PacienteParticular.sql](../db/view/PacienteParticular.sql): crea una **función que devuelve una tabla**, no una vista; recibe tipo y número de documento.
- [Medicos.sql](../db/view/Medicos.sql): crea `vw_medicos`, que relaciona `MEDICO` con `PERSONA` para consultar identidad y datos profesionales por matrícula.
- [vw_guardias.sql](../db/scripts/views/guardias/vw_guardias.sql): relaciona asignaciones, turnos, especialidades, médicos y personas.
- [vw_comentarios_visitas_medicas.sql](../db/scripts/views/comentarios/vw_comentarios_visitas_medicas.sql): relaciona los comentarios mediante `REGISTRA`; la fecha y el médico corresponden al recorrido.
- [vw_auditoria_guardias.sql](../db/scripts/views/auditoria/vw_auditoria_guardias.sql): expone los eventos de `AUDITORIA_GUARDIAS` y agrega información de médico, especialidad y turno cuando sigue disponible. Se usa desde una [consulta SQL manual](../db/scripts/views/auditoria/query_auditoria_guardias.sql); no tiene pantalla ni endpoint en la aplicación.

El comando `npm.cmd run db:aplicar` ejecuta la lista de scripts de [aplicar-sql.ps1](../app/scripts/aplicar-sql.ps1). Los archivos `query_*.sql` son ejemplos de consulta manual, no archivos que la aplicación lea o ejecute en cada solicitud.

## 3 Transacciones

Las transacciones de negocio están dentro de **los cuatro procedimientos de escritura**: ingreso, traslado, egreso y generación mensual. La aplicación los invoca; no abre una transacción adicional para estas operaciones.

El patrón utilizado es:

```sql
BEGIN TRY
    BEGIN TRANSACTION;
    -- Validaciones y cambios relacionados.
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
```

**Ejemplo:** un traslado debe ocupar la cama destino, liberar la anterior y registrar una nueva asignación. Los tres cambios se confirman juntos; si uno falla, la transacción los revierte. Véase [TrasladarPaciente.sql](../db/scripts/TrasladarPaciente.sql#L21).

Para coordinar usuarios concurrentes, los movimientos comparten el bloqueo `Hospital_Movimientos`. El generador utiliza `Hospital_Guardias`, que también coordina generaciones de meses vecinos. Se obtienen con `sys.sp_getapplock`; los movimientos además usan `UPDLOCK` y `HOLDLOCK` sobre los datos que validan o modifican.

Los registros creados por los triggers de auditoría pertenecen a la misma transacción: si se revierte el cambio, también se revierte su registro. Los bloques `TRY/CATCH` de [auditoria.ts](../app/lib/operaciones/auditoria.ts#L22) limpian el contexto del usuario; por sí solos no crean una transacción.

## 4 Procedimientos almacenados y triggers

Un procedimiento se ejecuta explícitamente desde la aplicación; un trigger se dispara automáticamente ante una operación sobre su tabla.

### Procedimientos del proyecto

| Procedimiento | Responsabilidad | Script que lo define |
| --- | --- | --- |
| `detalle_camas_disponibles` | Devuelve las camas libres con datos de sector y habitación. Es de lectura y no abre una transacción explícita | [area_de_internaciones.sql](../db/area_de_internaciones.sql#L20) |
| `IngresarPaciente` | Valida al paciente, crea la internación, ocupa la cama y registra la primera asignación | [IngresarPaciente.sql](../db/scripts/IngresarPaciente.sql#L6) |
| `TrasladarPaciente` | Comprueba la internación abierta, toma la última cama y registra el cambio de ubicación | [TrasladarPaciente.sql](../db/scripts/TrasladarPaciente.sql#L6) |
| `EgresarPaciente` | Cierra la internación y libera su última cama; también admite una internación sin asignación | [EgresarPaciente.sql](../db/scripts/EgresarPaciente.sql#L6) |
| `GenerarGuardiasMensuales` | Crea tres turnos diarios y asigna un médico por especialidad y franja, considerando disponibilidad, vacaciones, máximos y días no consecutivos | [GenerarGuardiasMensuales.sql](../db/scripts/GenerarGuardiasMensuales.sql#L4) |

El generador es una heurística: puede no encontrar una distribución aunque exista otra combinación posible. Si falla, revierte la generación. Por defecto no reemplaza asignaciones existentes; el reemplazo debe solicitarse y se rechaza si el mes ya tiene recorridos registrados.

`detalle_camas_disponibles` se invoca con `.execute(...)`. Las escrituras pasan por [llamadaAuditada](../app/lib/operaciones/auditoria.ts#L15), que arma un batch con `EXEC` y lo envía mediante `.query(...)`. En ambos casos la lógica del procedimiento se ejecuta en SQL Server.

### Triggers de auditoría

Los seis se definen en [auditoria_guardias.sql](../db/scripts/auditoria_guardias.sql).

| Trigger | Tabla | Qué registra o controla |
| --- | --- | --- |
| `trg_aud_medico` | `MEDICO` | Altas, bajas y cambios de `max_guardias`, incluidos cambios con `NULL` |
| `trg_aud_se_especializa` | `SE_ESPECIALIZA` | Altas, bajas y cambios de habilitación `hace_guardia` |
| `trg_aud_vacaciones` | `PERIODO_DE_VACACIONES` | Altas, bajas y cambios de fechas de vacaciones |
| `trg_aud_turno` | `TURNO` | Altas, bajas y cambios de fecha u horario |
| `trg_aud_hace_guardia` | `HACE_GUARDIA_EN` | Altas y bajas de asignaciones; un cambio de clave se refleja como baja y alta |
| `trg_aud_proteger` | `AUDITORIA_GUARDIAS` | Bloquea `UPDATE` y `DELETE` del historial mediante un trigger `INSTEAD OF` |

Los primeros cinco son `AFTER INSERT, UPDATE, DELETE` y guardan operación, clave, valores anteriores/nuevos, usuario, equipo y fecha. El usuario web se toma de la sesión firmada y se establece con `sys.sp_set_session_context` en la misma conexión que ejecuta el procedimiento. Se limpia tanto en éxito como en error. Sin contexto web, se registra el login SQL.

El [DDL completo](<../db/scripts/CREATE DATABASE Hospital;.sql>) también define `trg_persona_baja` y `trg_persona_borrar` para baja lógica e historial de personas. Esos triggers no forman parte de la lista del instalador incremental; no deben confundirse con los seis de auditoría de guardias.

## 5 Índices implementados

Un índice permite localizar filas con menos lectura de datos; también tiene un costo de mantenimiento cuando se escribe. Los cinco índices de rendimiento se definen en [indices.sql](../db/scripts/indices.sql), con comprobaciones para no volver a crearlos si ya existen.

| Índice | Tabla y columnas clave | Finalidad |
| --- | --- | --- |
| `IX_CAMA_Libre` | `CAMA(nro_habitacion, nro_cama)`; filtrado por `estado_cama = 'Libre'` | Buscar disponibilidad usando solo las camas libres |
| `IX_HABITACION_id_sector` | `HABITACION(id_sector, nro_habitacion)` | Localizar habitaciones por sector |
| `IX_MEDICO_documento` | `MEDICO(tipo_doc, nro_doc)` | Buscar médicos por documento y relacionarlos con `PERSONA` |
| `IX_INTERNACION_paciente` | `INTERNACION(tipo_doc, nro_doc, fecha_fin_int)` | Localizar internaciones e historial de un paciente |
| `IX_INTERNACION_matricula` | `INTERNACION(matricula, fecha_fin_int)` | Localizar internaciones asociadas al médico principal |

Estos cinco son `NONCLUSTERED`. Los campos `INCLUDE` agregan datos a sus entradas sin formar parte de la clave: estado en camas; piso/orientación en habitaciones; y fechas, matrícula o documento en los índices de internación.

Además, [users.sql](../db/scripts/users.sql) define `UX_USUARIO_persona`: un índice **único y filtrado** sobre `(tipo_doc, nro_doc)` cuando `tipo_doc IS NOT NULL`. Evita varias cuentas para la misma persona y admite administradores sin documento asociado.

Las restricciones `PRIMARY KEY` de las tablas y `UNIQUE`, como `UQ_USUARIO_username`, también generan índices. Por eso los cinco índices de rendimiento no representan el total de índices de Hospital. El optimizador decide cuáles utilizar según cada consulta; su creación no implica que se usen en todas las búsquedas.
