# Sistema de internaciones

Aplicación Next.js con App Router y TypeScript. Node.js 24 recomendado para ejecutar las pruebas TypeScript sin dependencias adicionales.

Para estudiar y presentar: [guía de conexión, consultas, transacciones, procedimientos, triggers e índices](../docs/guia-presentacion-base-de-datos.md).

## Arranque completo en localhost

Desde la raíz del repositorio, con Node.js 24+, SQL Server local iniciado y `sqlcmd` instalado:

```powershell
.\iniciar-local.cmd
```

El script instala las dependencias de `app`, crea Hospital con `db/scripts/CREATE DATABASE Hospital;.sql` si falta y ejecuta `db/seed/poblar_hospital.sql` cuando las 18 tablas están vacías. La carga se envuelve en una transacción. Si la base ya tiene datos, los conserva. Después instala usuarios, vistas, procedimientos, triggers e índices con el instalador existente y ejecuta Next.js en `http://localhost:3000`, accesible solo desde la máquina local. Ctrl+C detiene el servidor.

Reutiliza `app/.local/database.json` si existe; de lo contrario utiliza autenticación Windows contra `localhost:1433`, con confianza en el certificado local. Windows requiere ODBC Driver 18. La cuenta SQL usada debe tener permisos para crear la base y sus objetos. `AUTH_SECRET` se genera en `app/.env.local` si falta; ambos archivos quedan fuera de Git.

Si `admin` no existe, crea esa cuenta web con una contraseña aleatoria y la muestra una sola vez en la terminal. Si existe, conserva su contraseña. Para elegir una contraseña inicial o usar autenticación SQL se pueden pasar valores SecureString desde PowerShell:

```powershell
# SQL Express con instancia nombrada (sin puerto explícito).
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\iniciar-local.ps1 -Servidor 'localhost\SQLEXPRESS' -PuertoSql 0

# Cuenta SQL; la contraseña no se incluye en la línea de comandos.
$credencialSql = Get-Credential
.\iniciar-local.ps1 -Autenticacion sql -UsuarioSql $credencialSql.UserName -ContrasenaSql $credencialSql.Password

# Solo preparar la base y configuración, sin iniciar Next.js.
.\iniciar-local.cmd -SoloPreparar

# Otro puerto para la aplicación.
.\iniciar-local.cmd -Puerto 3001
```

`-ClaveAdmin (Read-Host -AsSecureString)` permite elegir la clave al crear la cuenta; no modifica una cuenta existente. `-OmitirDependencias` omite `npm ci` si ya se instalaron las dependencias. En los arranques normales, una marca local del lockfile evita reinstalarlas mientras no cambie `app/package-lock.json`.

Desde esta carpeta:

```powershell
npm.cmd run dev
npm.cmd test
npm.cmd run lint
npm.cmd run build
```

En otros shells se puede usar `npm` directamente. `npm.cmd` evita el bloqueo de scripts de PowerShell.

## Pantallas

- `/`: inicio y navegación.
- `/guardias`: generar, reemplazar explícitamente y consultar guardias del mes, con detalle y resumen por médico/especialidad (administrador).
- `/movimientos`: ingreso, traslado y egreso mediante procedimientos transaccionales de SQL Server (administrador).
- `/pacientes`: paciente particular, listado de pacientes e historial desde las vistas entregadas.
- `/medicos`: consulta de datos del médico por matrícula mediante `dbo.vw_medicos`.
- `/habitaciones`: disponibilidad por sector y detalle paginado de camas.
- `/internaciones`: búsqueda de comentarios por número de internación.
- `/configuracion`: formulario para guardar y probar una conexión SQL Server, con autenticación SQL o Windows integrada.

La configuración se administra desde localhost y se guarda en `.local/database.json`, excluido de Git. La contraseña SQL se almacena en ese archivo local y no se devuelve al navegador. Windows requiere ODBC Driver 18 for SQL Server instalado y utiliza la identidad del proceso de la aplicación. Ver [configuración de conexión](../docs/configuracion-conexion.md).

## Integración de datos

Los componentes consumen la API; el servicio depende del contrato `ConsultasHospital` de `lib/hospital/contracts.ts`. Implementar ese puerto en un adaptador SQL exclusivo de servidor y conectarlo en `lib/server/hospital.ts` permite incorporar las consultas sin cambiar las pantallas.

Las lecturas y operaciones usan SQL Server real. Q-01 conserva sectores con cero camas libres; Q-02 invoca `dbo.detalle_camas_disponibles`; Q-03 consulta comentarios con paginación. `lib/operaciones/model.ts` define los contratos y validaciones nuevos; `lib/operaciones/repositorio.ts` contiene las lecturas comentadas e invocaciones de procedimientos, y `lib/server/operaciones.ts` ejecuta con el pool compartido y controla permisos/origen. Las transacciones y el algoritmo mensual permanecen dentro de SQL Server.

API disponible:

- `GET /api/sectores/camas-libres`
- `GET /api/sectores/[idSector]/camas-libres?pagina=1&tamanio=20`
- `GET /api/internaciones/[idInternacion]/comentarios?pagina=1&tamanio=20`
- `GET /api/pacientes` y `GET /api/pacientes/particular?tipoDoc=DNI&nroDoc=99000000`
- `GET /api/medicos/particular?matricula=0` (matrícula válida entre 0 y 32767).
- `GET /api/internaciones` (opcional: tipoDoc y nroDoc)
- `GET /api/guardias?anio=2027&mes=1` y `POST /api/guardias`
- `POST /api/internaciones/ingreso`, `/api/internaciones/traslado`, `/api/internaciones/egreso`

Las respuestas distinguen éxito, validación, entidad inexistente e indisponibilidad, y desactivan el almacenamiento en caché.

Ver [contratos de datos](../docs/contratos-datos.md), [estado actual](../docs/estado-implementacion-app.md), [plan](../docs/plan-frontend-backend.md) y [dependencias DB](../docs/solicitudes-db.md).

Instalación desde esta carpeta: `npm.cmd run db:aplicar` usa la conexión guardada y aplica la migración aditiva de `PERSONA.activo` si falta, `USUARIO`, los seeds de cuentas del commit `57b9977`, las vistas/función, procedimientos, cinco índices y la auditoría. Los seeds omiten cuentas ya existentes y no reemplazan sus contraseñas; las cuentas con documento requieren la persona correspondiente. `npm.cmd run db:verificar` comprueba los objetos sin reinstalarlos. No recrea la base ni carga el seed hospitalario. Requiere sqlcmd y permisos DDL; la aplicación necesita SELECT y EXECUTE.

El login usa `dbo.USUARIO` y bcrypt, conforme al último commit de angelinagb ya integrado en main; no lee el archivo de usuarios JSON. La sesión firmada conserva username, rol y documento cuando corresponde.

La carpeta `views` ahora está en `db/scripts/views/`. `vw_guardias` y `vw_comentarios_visitas_medicas` alimentan las consultas de las pantallas existentes. La vista y consulta SQL de auditoría usan exclusivamente `AUDITORIA_GUARDIAS`; se eliminó el log alternativo. No se agregó pantalla de auditoría.

En las escrituras web, `lib/operaciones/auditoria.ts` fija `SESSION_CONTEXT('usuario_web')` con el username de la cookie firmada y ejecuta el procedimiento en el mismo batch/conexión. Limpia el contexto tanto al confirmar como al fallar; ante cancelación o pérdida de conexión se descarta el pool. El autor no se toma del formulario. Los cambios desde SSMS sin contexto web registran el login SQL. La tabla de auditoría conserva eventos y bloquea UPDATE/DELETE.

Pruebas: `npm.cmd run test:sql` usa fixtures con rollback en Hospital local; `npm.cmd run test:operaciones` prueba un servidor temporal por HTTP y limpia sus registros sintéticos. Requiere compilar primero. Las secuencias IDENTITY pueden avanzar. Ver [inconsistencias, correcciones y limitaciones](../docs/solicitudes-db.md).

`npm.cmd run test:auditoria` prueba logins reales temporales, autores concurrentes sobre una única conexión, generación/reemplazo, vistas, limpieza de contexto tras éxito/error y fallback SQL. Revierte los cambios auditados y elimina las cuentas temporales. Las pruebas SQL que se confirman, como algunos fixtures de `test:operaciones`, dejan sus eventos en la auditoría por diseño.
