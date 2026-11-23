# Implementación: asignación mensual de guardias

## Objetos entregados

- `db/scripts/GenerarGuardiasMensuales.sql`: procedimiento `dbo.GenerarGuardiasMensuales`.
- `db/scripts/ValidarGuardiasMensuales.sql`: batch de comprobaciones independientes sobre un mes ya generado.

## Uso

Ejecutar el script de creación del procedimiento una vez sobre la base `Hospital`. Luego, para generar un mes sin asignaciones existentes:

```sql
EXEC dbo.GenerarGuardiasMensuales @Anio = 2027, @Mes = 1;
```

El procedimiento devuelve dos resultados: el detalle por fecha/franja/especialidad y el resumen mensual de guardias por médico y especialidad. No genera ni reemplaza el mes si existen recorridos registrados asociados a sus rondas.

Si el mes ya tiene asignaciones, por defecto se rechaza para evitar sobrescribirlas. `@Reemplazar = 1` permite regenerar, pero se bloquea si hay recorridos registrados en ese mes:

```sql
EXEC dbo.GenerarGuardiasMensuales @Anio = 2027, @Mes = 1, @Reemplazar = 1;
```

El segundo script de validación debe configurarse con el mismo año y mes y ejecutarse después de la generación.

## Reglas implementadas y supuestos

1. Se generan tres turnos por fecha con las franjas `00:00:00–07:59:59`, `08:00:00–15:59:59` y `16:00:00–23:59:59`, compatibles con el `CHECK` de horas vigente.
2. Se asigna exactamente un médico por especialidad y franja. Esto sigue el patrón del seed y concreta el mínimo de cobertura, aunque la documentación no confirma explícitamente si el grupo quiere exactamente uno.
3. Solo se consideran médicos con persona activa y `SE_ESPECIALIZA.hace_guardia = 1`.
4. Las vacaciones se interpretan inclusivas en ambos extremos.
5. Cada médico puede cubrir como máximo una especialidad/franja por fecha y no puede trabajar días consecutivos, incluso entre el mes planificado y las asignaciones ya existentes de los meses vecinos.
6. `MEDICO.max_guardias` se interpreta como máximo de guardias del mes, global entre especialidades. Si es `NULL`, no aplica máximo.
7. La equidad se intenta mediante un algoritmo greedy: primero el turno con menos candidatos; para el médico, prioriza a quien no estará disponible al día siguiente, luego menor proporción de guardias/capacidad en la especialidad, menor total mensual, menor disponibilidad y desempate rotativo determinista. También realiza chequeos previos de cobertura diaria, días adyacentes y capacidad mensual agregada.
8. Se crea el calendario de `TURNO` que falte. Si existen turnos con horarios distintos, o duplicados para una fecha/franja, se aborta.
9. La generación se hace dentro de una transacción, con bloqueo de aplicación global para coordinar meses vecinos y `XACT_ABORT`; cualquier cobertura imposible revierte también los turnos creados.
10. No se crean `RONDA` ni puntos de control. La relación entre ronda recurrente y turno fechado continúa pendiente de definición y el DDL principal presenta diferencias de longitud en `RONDA.dia_sem`.

## Limitaciones conocidas

El planificador es una heurística, no un solver completo: si se queda sin candidatos, revierte y reporta cobertura imposible, pero puede rechazar una distribución que sería posible con otra combinación de decisiones. No se puede afirmar optimalidad matemática de la equidad. La integración se probó en Hospital local el 2026-11-22 con fixtures reversibles: febrero bisiesto de 29 días, cobertura por especialidad, ausencia de guardias consecutivas y reemplazo. La interfaz y los contratos están documentados en solicitudes-db.md.

## Casos de prueba recomendados

- Mes de 28, 29, 30 y 31 días con seis médicos habilitados por especialidad.
- Médico con vacaciones en la mitad del mes y otro sin vacaciones.
- `max_guardias = 0`, máximo menor que la demanda y `max_guardias = NULL`.
- Médico inactivo o `hace_guardia = 0`.
- Especialidad sin médicos habilitados.
- Médico con dos especialidades para confirmar que no recibe más de una guardia en un mismo día.
- Médico asignado el último día del mes anterior o el primer día del mes siguiente para verificar el límite de días consecutivos.
- Mes ya asignado: rechazo por defecto; reemplazo permitido sin recorridos; reemplazo rechazado si hay recorridos.
- Calendario con turnos duplicados o franjas ajenas a las definidas.

El script `ValidarGuardiasMensuales.sql` verifica las invariantes principales de la asignación persistida.
