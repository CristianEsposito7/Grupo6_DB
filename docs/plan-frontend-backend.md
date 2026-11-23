Actualización vigente 2026-11-22: guardias mensuales, ingreso/traslado/egreso y vistas de pacientes están integrados y probados en Hospital local. Se instalaron los cinco índices y la migración aditiva de activo. Las transacciones pertenecen a los procedimientos SQL; la aplicación solo los invoca. Ver [correcciones e inconsistencias pendientes](solicitudes-db.md). Las afirmaciones anteriores que indican que estas funciones faltan quedan como antecedentes.

# Plan de frontend y backend

Actualizado: 2026-11-03. Las decisiones del usuario autorizan avanzar con el frontend y las operaciones necesarias para este plan. El punto de confirmación del diagnóstico inicial queda superado para este alcance.

## Arquitectura acordada

```text
Frontend → API HTTP → Servicio de aplicación → ConsultasHospital → Adaptador SQL Server
```

Los DTO y el puerto de consultas están en `app/lib/hospital/contracts.ts`. El servicio no depende de `mssql`, SQL ni React. Los componentes no conocen tablas ni consultas; consumen JSON de los Route Handlers. Solo el adaptador del servidor conocerá SQL parametrizado y mapeará los resultados a los DTO. El punto de conexión está en `app/lib/server/hospital.ts`.

El contrato completo y ejemplos se describen en [contratos-datos.md](contratos-datos.md). Las reglas acordadas se registran en [estado-implementacion-app.md](estado-implementacion-app.md).

## Incremento actual: contratos y consumo en frontend

- Inicio, navegación, `/habitaciones` y `/internaciones`.
- Puerto de lectura `ConsultasHospital` para Q-01, Q-02 y Q-03.
- Servicio con identificación desde cero para sector/internación, paginación y entidades inexistentes.
- Validaciones funcionales acordadas para futuras operaciones de escritura.
- GET `/api/sectores/camas-libres`, `/api/sectores/[idSector]/camas-libres` y `/api/internaciones/[idInternacion]/comentarios`.
- Interfaz con carga, error, vacío, paginación, fecha/médico de recorrido e internación sin médico principal.
- Respuesta explícita 503 mientras no esté conectado el adaptador. No se incluyen datos demostrativos como si fueran datos reales.
- Pruebas aisladas con una implementación de prueba del contrato.

Este incremento permite conectar las consultas sin reescribir las pantallas. No completa todavía la infraestructura SQL ni el conjunto del sistema.

## Siguiente incremento: SQL Server

Actualización: ya se implementaron el formulario de configuración, su almacenamiento local y la prueba de conexión de solo lectura. El detalle está en [configuracion-conexion.md](configuracion-conexion.md). Los siguientes puntos describen la integración pendiente para las consultas del hospital, que todavía no usan la conexión guardada.

1. Configurar conexión reutilizable de servidor y `.env.example`, sin credenciales versionadas. Elegir controlador al confirmar autenticación.
2. Adaptar el `.gitignore` de `app/` para permitir versionar `.env.example`.
3. Implementar un adaptador que cumpla `ConsultasHospital`, con consultas parametrizadas y nombres del esquema acordado verificados. Usar `fecha_ingreso` al incorporar médicos.
4. Inyectarlo en el punto de composición del servidor y agregar diagnóstico no sensible.
5. Probar Q-01, Q-02 y Q-03 con datos del equipo, incluyendo sector cero, cero camas libres e internación sin comentarios ni médico principal.

Con `cacheComponents` habilitado, las consultas se ejecutan al recibir la solicitud. Los endpoints devuelven `Cache-Control: no-store`; no se agregará caché compartida de datos clínicos.

## Próximos módulos y escrituras

| Incremento | Alcance | Dependencias |
| --- | --- | --- |
| Personas y médicos | Listados, búsqueda y formularios de operaciones necesarias del plan | Contratos por operación y catálogo real; usar claves del modelo |
| Infraestructura | Sectores, habitaciones con sector obligatorio y camas de numeración positiva | Constraints y permisos de escritura; validar entradas en servidor |
| Internaciones | Listado y formularios; médico principal opcional | Procedimientos del equipo para ingreso, egreso, asignación y traslado compuestos |
| Rondas y recorridos | Códigos de día de dos letras, turnos nocturnos, comentarios de recorrido | Catálogo actualizado e interfaces de operaciones compuestas |
| Guardias y vacaciones | Vacaciones desde cero, consultas y propuesta mensual | Algoritmo e interfaces del equipo DB |
| Auditoría | Consulta y filtros | Fuente de auditoría e identidad/autorización |

Las escrituras necesarias están autorizadas por el usuario. Cada operación se incorporará mediante un contrato específico; no habrá un endpoint de SQL arbitrario ni un CRUD genérico que permita escribir cualquier tabla/campo. Se agregará DML simple parametrizado cuando corresponda. Las operaciones compuestas se delegan a una interfaz atómica del equipo y no se fraccionan en consultas independientes.

## Verificación y límites

Ejecutar pruebas, lint y build por incremento; comprobar integración real cuando exista conexión. Las pruebas aisladas usan datos exclusivamente de prueba, no crean seeds ni validan que SQL Server esté disponible.

Errores HTTP: 400 validación, 404 entidad inexistente, 409 conflicto de escritura al incorporarlas, 500 error inesperado y 503 dependencia no disponible. Las respuestas no exponen SQL, credenciales ni trazas. Los errores 401/403 dependerán del mecanismo de autenticación acordado.

No se modifica `db/`, no se implementa DDL, migraciones, triggers, procedimientos, transacciones ni algoritmo SQL de guardias. Las dependencias restantes se detallan en [solicitudes-db.md](solicitudes-db.md).
