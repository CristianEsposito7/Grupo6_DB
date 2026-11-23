Actualización de usuarios y auditoría 2026-11-22: el commit 57b9977 de angelinagb ya está en main y su tabla USUARIO/seeds están aplicados. views se trasladó a db/scripts/views; las tres vistas están instaladas y se eliminó el log alternativo. La auditoría canónica registra el username del login web mediante contexto SQL fijado y limpiado en la misma conexión; sin sesión web registra el login SQL. Ver app/README.md y solicitudes-db.md. No se agregó pantalla de auditoría.

Actualización vigente 2026-11-22: guardias mensuales, ingreso/traslado/egreso y vistas de pacientes están integrados y probados en Hospital local. Se instalaron los cinco índices y la migración aditiva de activo. Las transacciones pertenecen a los procedimientos SQL; la aplicación solo los invoca. Ver [correcciones e inconsistencias pendientes](solicitudes-db.md). Las afirmaciones anteriores que indican que estas funciones faltan quedan como antecedentes.

# Estado de implementación de la aplicación

Actualizado: 2026-11-03. Diagnóstico inicial: 2026-10-31.

## Decisiones confirmadas por el equipo

Estas instrucciones del usuario reemplazan las dudas del diagnóstico y las condiciones anteriores del plan v2 que entren en contradicción.

| Tema | Regla acordada para la aplicación |
| --- | --- |
| Rondas | Asumir `RONDA.dia_sem CHAR(2)`, con códigos `LU`, `MA`, `MI`, `JU`, `VI`, `SA`, `DO` |
| Turnos | Inicio y fin diferentes; pueden cruzar medianoche. Si fin es menor que inicio, termina al día siguiente; horas iguales son inválidas |
| Habitación | Número desde 1; siempre asociada a un sector |
| Cama | Número desde 1; identidad compuesta `(nro_habitacion, nro_cama)` |
| Vacaciones | El número de vacación puede ser 0 |
| Otras identidades | No aplicar la restricción positiva de habitación/cama a sector o internación, cuyos IDs pueden ser 0 |
| Unicidad | Seguir las claves declaradas en el modelo; no inferir ni añadir otras claves. Verificar su implementación al integrar SQL |
| Médico | Usar el campo acordado `fecha_ingreso` |
| Internación | Puede no tener médico principal asignado |
| Comentarios | Pueden no existir; mostrar fecha/hora y médico del recorrido, que puede diferir del médico principal |
| Escrituras | Autorizadas las operaciones necesarias para el plan de frontend; no hace falta volver a pedir autorización para cada operación simple comprendida en ese alcance |
| Arquitectura | Separar consultas SQL y aplicación mediante contratos explícitos de datos; el frontend consume esos contratos mediante la API |

Las validaciones de aplicación no reemplazan las garantías de integridad de SQL Server. No se modificó el script SQL ni se ejecutaron cambios en la base. Las diferencias aún presentes en el script deben ser reconciliadas por el equipo DB; las reglas anteriores no afirman que ya estén desplegadas.

## Implementación actual

- Inicio y navegación en español hacia `/habitaciones` e `/internaciones`, con diseño adaptable.
- Contratos TypeScript independientes de SQL y React en `app/lib/hospital/contracts.ts`.
- Servicio con acceso a datos inyectable, validación de filtros y paginación.
- Validaciones de turnos nocturnos, días de ronda, números de habitación/cama/vacación, sector obligatorio y matrícula opcional.
- API GET para disponibilidad por sector, detalle de camas y comentarios de internación.
- Frontend consumidor de la API con carga, errores, páginas vacías, reintento y paginación; comentarios con fecha del recorrido y autor, y médico principal opcional.
- Adaptador SQL conectado en `app/lib/server/hospital.ts`. Q-01 consulta disponibilidad; Q-02 usa `dbo.detalle_camas_disponibles`; Q-03 obtiene el resumen de internación y comentarios paginados mediante SQL parametrizado. La conexión se toma de la configuración local.
- Pruebas aisladas del servicio, validaciones y respuestas HTTP con un adaptador de prueba; sin datos reales ni seeds.

Se agregó `/configuracion` para guardar y probar conexiones SQL Server con autenticación SQL o Windows. La configuración queda en un archivo local excluido de Git y la prueba abre un pool temporal para ejecutar solo SELECT 1. Ver [configuracion-conexion.md](configuracion-conexion.md).

Los adaptadores de lectura están implementados, pero falta probarlos contra una instancia real de SQL Server y verificar los permisos y el procedimiento `dbo.detalle_camas_disponibles`. No están implementados los formularios de escritura, el resto de los módulos, autenticación de usuarios de la aplicación, guardias ni auditoría.

## Esquema inspeccionado

El repositorio contiene Next.js 16.4.3 / React 19.3.0 y el script `CREATE DATABASE Hospital;.sql`, con las 18 tablas de referencia. Por pedido explícito del usuario se agregó `db/seed/poblar_hospital.sql`, generado con los diccionarios de nombres y apellidos; no fue ejecutado. El script de creación tiene un trigger de borrado de PERSONA; no se encontraron procedimientos de operaciones compuestas, guardias ni auditoría. No se comprobó una instancia desplegada. Los PDF académicos citados en el plan no están en el repositorio inspeccionado.

La [revisión actual del esquema y guía de población](revision-esquema-hospital.md) registra que CHAR(2) y sector obligatorio ya están corregidos en el archivo, mientras que nombre de fecha de ingreso, habitación/cama positivas y turnos siguen pendientes. El generador se adapta explícitamente al nombre físico actual; no se modificó el esquema ni los contratos de la aplicación.

La lectura de disponibilidad usará `CAMA.estado_cama`, sin reconstruir ocupación desde asignaciones. La ausencia de una fecha propia del comentario se resuelve mostrando la del recorrido, por decisión del equipo. El modelo de aplicación no contempla habitaciones sin sector.

## Verificación

- `npm test`: 15 pruebas aprobadas de reglas de negocio, validación, inyección del adaptador, listas vacías, entidades inexistentes, indisponibilidad, configuración/almacenamiento de conexión y ocultación de errores internos. Ejecutado en Node 22.16.0 con strip-types.
- Lint y build no se ejecutaron en esta revisión: las dependencias no están instaladas en el ZIP.
- No se verificó la API contra SQL Server real. La ejecución de tests solo valida la capa de servicio y no sustituye pruebas de integración de las consultas SQL.
- Se sustituyeron las fuentes remotas de la plantilla por fuentes del sistema para permitir compilación sin descarga de Google Fonts. No se agregaron dependencias: Next.js resuelve internamente el marcador `server-only`.
- Verificación visual/interactiva pendiente: el navegador integrado no pudo iniciar por un fallo de metadatos del entorno. Las comprobaciones HTTP no sustituyen esa revisión.
- Prueba HTTP de conexión contra un destino local inaccesible: errores seguros con ambos controladores cargados. Falta comprobar una conexión exitosa y resultados SQL con una instancia real del usuario.

Git rechaza consultar el estado por propiedad del repositorio (`dubious ownership`); no se cambió su configuración global ni se pudo certificar el estado previo mediante Git.

## Pendientes

Consultar [solicitudes-db.md](solicitudes-db.md) para dependencias reales de integración y [contratos-datos.md](contratos-datos.md) para conectar consultas sin cambiar componentes.
