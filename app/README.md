# Sistema de internaciones

Aplicación Next.js con App Router y TypeScript. Node.js 24 recomendado para ejecutar las pruebas TypeScript sin dependencias adicionales.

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
- `/habitaciones`: disponibilidad por sector y detalle paginado de camas.
- `/internaciones`: búsqueda de comentarios por número de internación.
- `/configuracion`: formulario para guardar y probar una conexión SQL Server, con autenticación SQL o Windows integrada.

La configuración se administra desde localhost y se guarda en `.local/database.json`, excluido de Git. La contraseña SQL se almacena en ese archivo local y no se devuelve al navegador. Windows requiere ODBC Driver 18 for SQL Server instalado y utiliza la identidad del proceso de la aplicación. Ver [configuración de conexión](../docs/configuracion-conexion.md).

## Integración de datos

Los componentes consumen la API; el servicio depende del contrato `ConsultasHospital` de `lib/hospital/contracts.ts`. Implementar ese puerto en un adaptador SQL exclusivo de servidor y conectarlo en `lib/server/hospital.ts` permite incorporar las consultas sin cambiar las pantallas.

La integración de las consultas del hospital todavía está pendiente. La configuración y su prueba de conexión ya están implementadas; el proveedor de camas/comentarios sigue devolviendo HTTP 503 y no consume todavía la configuración guardada. No devuelve datos de demostración. Las únicas implementaciones con datos de prueba se encuentran en los tests.

API disponible:

- `GET /api/sectores/camas-libres`
- `GET /api/sectores/[idSector]/camas-libres?pagina=1&tamanio=20`
- `GET /api/internaciones/[idInternacion]/comentarios?pagina=1&tamanio=20`

Las respuestas distinguen éxito, validación, entidad inexistente e indisponibilidad, y desactivan el almacenamiento en caché.

Ver [contratos de datos](../docs/contratos-datos.md), [estado actual](../docs/estado-implementacion-app.md), [plan](../docs/plan-frontend-backend.md) y [dependencias DB](../docs/solicitudes-db.md).

Las escrituras necesarias del plan están autorizadas, pero todavía no se implementaron. Las operaciones compuestas dependerán de interfaces transaccionales del equipo DB. La aplicación no crea ni modifica el esquema, procedimientos, triggers o migraciones.
