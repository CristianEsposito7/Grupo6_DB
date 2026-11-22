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

La configuración y prueba de conexión, y el adaptador SQL de las consultas de lectura, están implementados. Q-01 consulta camas libres por sector; Q-02 invoca `dbo.detalle_camas_disponibles`; Q-03 consulta comentarios por internación con paginación. Falta verificar los resultados contra una instancia real de SQL Server. No se devuelven datos de demostración.

API disponible:

- `GET /api/sectores/camas-libres`
- `GET /api/sectores/[idSector]/camas-libres?pagina=1&tamanio=20`
- `GET /api/internaciones/[idInternacion]/comentarios?pagina=1&tamanio=20`

Las respuestas distinguen éxito, validación, entidad inexistente e indisponibilidad, y desactivan el almacenamiento en caché.

Ver [contratos de datos](../docs/contratos-datos.md), [estado actual](../docs/estado-implementacion-app.md), [plan](../docs/plan-frontend-backend.md) y [dependencias DB](../docs/solicitudes-db.md).

Las escrituras necesarias del plan están autorizadas, pero todavía no se implementaron. Las operaciones compuestas dependerán de interfaces transaccionales del equipo DB. La aplicación no crea ni modifica el esquema, procedimientos, triggers o migraciones.
