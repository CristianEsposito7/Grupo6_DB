# Contratos de datos para la aplicación

Fecha: 2026-11-03. Definición ejecutable: `app/lib/hospital/contracts.ts`.

## Cómo conectar las consultas

1. Crear un adaptador exclusivo de servidor que implemente `ConsultasHospital`.
2. Escribir dentro del adaptador las consultas parametrizadas, o invocar las interfaces que entregue el equipo DB.
3. Mapear filas SQL a los DTO definidos; ningún componente consume `recordset`, nombres de tablas o tipos del controlador.
4. Reemplazar `origen` en `app/lib/server/hospital.ts` por el adaptador. El servicio, las rutas HTTP y el frontend siguen consumiendo la misma interfaz.

El origen actual lanza `NO_DISPONIBLE`; no realiza consultas. Los adaptadores de prueba solo se usan en los tests. El navegador no puede elegir un adaptador ni enviar SQL.

## Puerto de lectura

| Operación | Entrada | Salida |
| --- | --- | --- |
| `consultarDisponibilidad` | Ninguna | `DisponibilidadSector[]`: idSector, nombreSector, cantidadCamasLibres; incluir sectores con cero camas |
| `consultarCamasLibres` | idSector y paginación | `CamasSector`: sector y página de camas; NULL si el sector no existe |
| `consultarComentarios` | idInternacion y paginación | `ComentariosInternacion`: resumen de internación y página de comentarios; NULL si la internación no existe |

Una página contiene `elementos`, `total` (cantidad completa para el filtro), `pagina` y `tamanio`. Página predeterminada 1, tamaño 20; máximo 100 por página. Página fuera del total: lista vacía con el total real, no entidad inexistente. Orden de camas: habitación y cama ascendentes. Orden de comentarios: fecha/hora del recorrido e idComentario descendentes, para desempatar de forma estable dentro de la internación.

Una cama devuelve `nroHabitacion`, `nroCama`, `piso` y `orientacion`. Su clave es compuesta. Las habitaciones tienen sector; números de habitación/cama comienzan en 1. Sector e internación pueden ser 0.

Un comentario devuelve `idComentario`, `idRecorrido`, `texto` nullable, `fechaRecorrido`, `horaRecorrido` y `medico` (matricula, nombre, apellido). No inventar una fecha de creación de comentario. Fechas `YYYY-MM-DD` y horas `HH:mm:ss` son valores locales sin conversión UTC.

La internación devuelve id, paciente (documento compuesto, nombre y apellido), fechas de inicio/fin y `medicoPrincipal` nullable. El autor del comentario se obtiene del recorrido, nunca del médico principal de internación. No exigir comentarios para devolver una internación existente.

## HTTP consumido por el frontend

| Método y ruta | Resultado |
| --- | --- |
| GET `/api/sectores/camas-libres` | Lista de disponibilidad |
| GET `/api/sectores/0/camas-libres?pagina=1&tamanio=20` | Sector 0 y página de camas |
| GET `/api/internaciones/0/comentarios?pagina=1&tamanio=20` | Internación 0 y página de comentarios |

Éxito: `{ "ok": true, "datos": ... }`.

Error: `{ "ok": false, "error": { "codigo": "NO_DISPONIBLE", "mensaje": "..." } }`.

Validación inválida genera 400 antes de invocar el adaptador. Entidad inexistente genera 404. Dependencia no conectada genera 503. Un error inesperado produce 500 con mensaje genérico. La ausencia de resultados produce 200, nunca 503. El adaptador deberá traducir fallos de conectividad a errores de aplicación seguros, sin incluir mensajes SQL crudos.

## Operaciones integradas

El login del commit 57b9977 consulta dbo.USUARIO y verifica bcrypt. La sesión firmada incluye username, rol y documento opcional. Cada escritura autorizada crea un repositorio ligado a esa sesión; el autor de auditoría se parametriza desde el username verificado, nunca desde el cuerpo ni desde headers elegidos por el cliente. Contexto SQL y procedimiento se ejecutan en un único batch, con limpieza en éxito/error y descarte del pool si hay cancelación o fallo de conexión.

Las lecturas de guardias y comentarios usan dbo.vw_guardias y dbo.vw_comentarios_visitas_medicas de db/scripts/views. dbo.vw_auditoria_guardias consulta exclusivamente AUDITORIA_GUARDIAS y expone fecha_hora, usuario, equipo, clave, valores_anteriores/nuevos y las identidades interpretadas de la clave. Conserva registros aunque las referencias de médico o turno se hayan eliminado.

Desde 2026-11-22, `app/lib/operaciones/model.ts` define Ingreso, Traslado, Movimiento, Generacion, Guardia, ResumenGuardia, PacienteVista y DetalleInternacion. `app/lib/operaciones/repositorio.ts` separa los contratos de las sentencias SQL y de los procedimientos. Los movimientos devuelven `{ idInternacion, operacion }` después del COMMIT del procedimiento. El generador recibe `{ anio, mes, reemplazar }` y devuelve `{ detalle, resumen }`; reemplazar es booleano y su valor predeterminado es false.

Las escrituras requieren rol administrador y solicitudes del mismo origen. Los errores distinguen validación (400), falta de sesión (401), permisos (403), ausencia (404), conflicto de negocio (409), integración/conexión no disponible (503) y error interno (500). Ante una pérdida de conexión durante una escritura, consultar el estado antes de reintentar. Las rutas y las diferencias pendientes están en [solicitudes-db.md](solicitudes-db.md).

Las reglas ya implementadas en `app/lib/hospital/rules.ts` incluyen sector obligatorio, habitación/cama positivas, vacaciones desde cero, matrícula opcional, días de dos letras y turnos con horas diferentes que pueden cruzar medianoche. No sustituyen constraints ni procedimientos transaccionales del equipo.

El campo del médico acordado es `fecha_ingreso`, expuesto como `fechaIngreso` en el DTO. La adaptación al esquema debe hacerse explícitamente en el servidor, sin cambiar el contrato frontend ni utilizar nombres alternativos de manera silenciosa.
