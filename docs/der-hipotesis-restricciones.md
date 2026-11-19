# DER, hipótesis y restricciones del sistema hospitalario

Este documento consolida el **Diagrama Entidad-Relación (DER)** del sistema de
internaciones junto con las hipótesis académicas y las restricciones del modelo.
El DER se basa en el modelo relacional de referencia documentado en
[`app/CODEX_IMPLEMENTACION_SISTEMA_INTERNACIONES_v2.md`](../app/CODEX_IMPLEMENTACION_SISTEMA_INTERNACIONES_v2.md).
La correspondencia con el esquema SQL vigente y sus diferencias se encuentran en
[`docs/revision-esquema-hospital.md`](./revision-esquema-hospital.md).

> **Importante:** una hipótesis o regla del modelo conceptual no necesariamente
> está implementada mediante una FK, un `CHECK`, un `UNIQUE` o un procedimiento
> en el DDL actual. Las diferencias se indican explícitamente para evitar
> confundir el modelo esperado con las garantías reales de la base.

## 1. Diagrama Entidad-Relación

El siguiente diagrama utiliza notación Mermaid. Las entidades `ASIGNADO_A`,
`SE_ESPECIALIZA`, `PERIODO_DE_VACACIONES`, `HACE_GUARDIA_EN`,
`ES_PUNTO_DE_CONTROL_DE` y `REGISTRA` representan relaciones con atributos
propios o claves compuestas.

```mermaid
erDiagram
    PERSONA {
        varchar tipo_doc PK
        int nro_doc PK
        varchar apellido
        varchar nombre_persona
        boolean es_paciente
    }
    PACIENTE {
        varchar tipo_doc PK, FK
        int nro_doc PK, FK
        date fecha_nacimiento
        char sexo
    }
    MEDICO {
        int matricula PK
        varchar cuil_cuit
        image foto
        int max_guardias
        date fecha_ingreso
        varchar tipo_doc FK
        int nro_doc FK
    }
    INTERNACION {
        int id_int PK
        date fecha_inicio_int
        date fecha_fin_int
        varchar tipo_doc FK
        int nro_doc FK
        int matricula FK
    }
    ASIGNADO_A {
        int id_int PK, FK
        int nro_habitacion PK, FK
        tinyint nro_cama PK, FK
        date fecha_asignacion PK
        time hora_asignacion PK
    }
    SECTOR {
        int id_sector PK
        varchar nombre_sector
    }
    HABITACION {
        int nro_habitacion PK
        int piso
        char orientacion
        int id_sector FK
    }
    CAMA {
        int nro_habitacion PK, FK
        tinyint nro_cama PK
        varchar estado_cama
    }
    ESPECIALIDAD {
        int id_especialidad PK
        varchar nombre_especialidad
        varchar descripcion_especialidad
    }
    SE_ESPECIALIZA {
        int matricula PK, FK
        int id_especialidad PK, FK
        boolean hace_guardia
    }
    PERIODO_DE_VACACIONES {
        int matricula PK, FK
        int nro_vacacion PK
        date fecha_inicio_vac
        date fecha_fin_vac
    }
    TURNO {
        int id_turno PK
        date fecha_turno
        time hora_inicio_turno
        time hora_fin_turno
    }
    HACE_GUARDIA_EN {
        int matricula PK, FK
        int id_especialidad PK, FK
        int id_turno PK, FK
    }
    RONDA {
        int cod_ronda PK
        int id_turno FK
        char dia_sem
    }
    ES_PUNTO_DE_CONTROL_DE {
        int cod_ronda PK, FK
        int nro_habitacion PK, FK
    }
    RECORRIDO {
        int id_recorrido PK
        date fecha_recorrido
        time hora_recorrido
        int cod_ronda FK
        int matricula FK
        int id_especialidad FK
    }
    COMENTARIO {
        int id_coment PK
        varchar texto
    }
    REGISTRA {
        int id_int PK, FK
        int id_coment PK, FK
        int id_recorrido FK
    }

    PERSONA ||--o| PACIENTE : "puede ser"
    PERSONA ||--o| MEDICO : "puede ser"
    PACIENTE ||--o{ INTERNACION : "tiene"
    MEDICO o|--o{ INTERNACION : "es medico principal"
    INTERNACION ||--o{ ASIGNADO_A : "registra"
    CAMA ||--o{ ASIGNADO_A : "es asignada"
    SECTOR ||--o{ HABITACION : "contiene"
    HABITACION ||--o{ CAMA : "contiene"
    MEDICO ||--o{ SE_ESPECIALIZA : "se especializa"
    ESPECIALIDAD ||--o{ SE_ESPECIALIZA : "incluye"
    MEDICO ||--o{ PERIODO_DE_VACACIONES : "tiene"
    SE_ESPECIALIZA ||--o{ HACE_GUARDIA_EN : "realiza"
    TURNO ||--o{ HACE_GUARDIA_EN : "corresponde"
    TURNO ||--o{ RONDA : "define"
    RONDA ||--o{ ES_PUNTO_DE_CONTROL_DE : "incluye"
    HABITACION ||--o{ ES_PUNTO_DE_CONTROL_DE : "es controlada"
    RONDA ||--o{ RECORRIDO : "origina"
    SE_ESPECIALIZA ||--o{ RECORRIDO : "realiza"
    INTERNACION ||--o{ REGISTRA : "recibe"
    COMENTARIO ||--o{ REGISTRA : "se registra"
    RECORRIDO ||--o{ REGISTRA : "contiene"
```

### Claves principales y compuestas

| Relación | Clave primaria |
| --- | --- |
| `PERSONA` | (`tipo_doc`, `nro_doc`) |
| `PACIENTE` | (`tipo_doc`, `nro_doc`), también FK a `PERSONA` |
| `MEDICO` | `matricula` |
| `INTERNACION` | `id_int` |
| `ASIGNADO_A` | (`id_int`, `fecha_asignacion`, `hora_asignacion`) |
| `SECTOR` | `id_sector` |
| `HABITACION` | `nro_habitacion` |
| `CAMA` | (`nro_habitacion`, `nro_cama`) |
| `ESPECIALIDAD` | `id_especialidad` |
| `SE_ESPECIALIZA` | (`matricula`, `id_especialidad`) |
| `PERIODO_DE_VACACIONES` | (`matricula`, `nro_vacacion`) |
| `TURNO` | `id_turno` |
| `HACE_GUARDIA_EN` | (`matricula`, `id_turno`, `id_especialidad`) |
| `RONDA` | `cod_ronda` |
| `ES_PUNTO_DE_CONTROL_DE` | (`cod_ronda`, `nro_habitacion`) |
| `RECORRIDO` | `id_recorrido` |
| `COMENTARIO` | `id_coment` |
| `REGISTRA` | (`id_int`, `id_coment`) |

`ASIGNADO_A` tiene además como clave candidata conceptual
(`fecha_asignacion`, `hora_asignacion`, `nro_habitacion`, `nro_cama`), según el
modelo de referencia. La existencia de esa unicidad debe verificarse en el
catálogo antes de asumirla.

## 2. Hipótesis del modelo

Estas hipótesis describen el dominio y los datos esperados:

1. Una misma persona puede ser paciente y médico simultáneamente; se conserva
   una única fila en `PERSONA`.
2. No existen pacientes sin al menos una internación registrada.
3. Un médico puede tener cero, una o varias especialidades.
4. La numeración de habitaciones y camas es positiva. La numeración de
   habitaciones puede ser discontinua y se asocia con el piso.
5. Cada habitación pertenece a un sector y cada cama pertenece a una
   habitación.
6. Una internación puede no tener médico principal y puede no tener
   comentarios.
7. Una internación puede tener varias asignaciones de cama, incluyendo un
   traslado y el posterior retorno a una cama ya utilizada.
8. Una cama no puede tener ocupantes superpuestos; su estado actual debe ser
   consistente con las asignaciones activas.
9. Las rondas se definen por día de semana y turno. Una habitación no se repite
   dentro de una misma ronda y las habitaciones vacías se omiten del recorrido.
10. Un recorrido es realizado por un médico asociado a la especialidad
    correspondiente y pertenece a una ronda.
11. La fecha y hora del comentario son las del recorrido que lo originó; el
    comentario no necesita una fecha propia.
12. La planificación contempla tres turnos diarios por especialidad, evita días
    consecutivos y respeta vacaciones, máximos mensuales y disponibilidad.
13. Debe existir al menos un médico disponible por especialidad en cada guardia.
14. Un médico no puede ser el médico principal de su propia internación.
15. La fecha y hora de un recorrido no pueden ser futuras.

Las hipótesis 2, 8 y 12–15 requieren reglas entre varias filas o tablas. No se
consideran garantizadas por las claves foráneas del modelo.

## 3. Restricciones de dominio y de integridad

### 3.1 Restricciones declaradas para el modelo

- `PERSONA.es_paciente` es booleano.
- `PACIENTE.sexo` solo admite `M` o `F`.
- `HABITACION.piso` debe ser mayor o igual que cero.
- `HABITACION.orientacion` solo admite `E`, `O`, `N` o `S`.
- `CAMA.nro_cama` debe ser mayor que cero y `estado_cama` debe ser `Libre` u
  `Ocupada`.
- `INTERNACION.fecha_fin_int` puede ser `NULL`; cuando se informa, no puede
  ser anterior a `fecha_inicio_int`.
- `PERIODO_DE_VACACIONES.nro_vacacion` puede comenzar en cero y
  `fecha_inicio_vac` debe ser anterior a `fecha_fin_vac`.
- `SE_ESPECIALIZA.hace_guardia` es booleano.
- `TURNO.hora_inicio_turno` y `hora_fin_turno` deben ser diferentes. Se
  permiten turnos que crucen medianoche.
- `RONDA.dia_sem` utiliza códigos de dos letras para los siete días acordados:
  `L`, `M`, `m`, `J`, `V`, `S`, `D`.
- Las claves foráneas deben conservar la identidad de personas, médicos,
  pacientes, camas, especialidades, turnos, rondas y recorridos relacionados.

### 3.2 Estado del DDL vigente

El esquema actual contiene las 18 tablas y sus relaciones principales, pero
requiere estas verificaciones o ajustes antes de considerarlo completamente
alineado con el modelo:

| Tema | Estado del esquema vigente |
| --- | --- |
| Nombre de ingreso del médico | El SQL usa `fecha_de_ingreso`; el modelo acordado usa `fecha_ingreso`. |
| Número de habitación | El `CHECK >= 0` permite habitación `0`; debe exigirse un número positivo. |
| Número de cama | `TINYINT` permite `0` y no hay un `CHECK` que lo excluya. |
| Horas del turno | `fin >= inicio` permite duración cero y rechaza cruces de medianoche. |
| Identidad del médico y paciente | `MEDICO.nro_doc` e `INTERNACION.nro_doc` no son `NOT NULL` ni forman parte de sus PK. |
| Día de ronda | `RONDA.dia_sem` no es `NOT NULL`; el `CHECK` de valores no obliga a informarlo. |
| Claves candidatas | No están implementadas todas las unicidades indicadas por el modelo de referencia. |
| Indicador de paciente | No se garantiza que `PERSONA.es_paciente` coincida con una fila en `PACIENTE`. |
| Ocupación e internaciones | No se impiden asignaciones fuera de la internación, ocupantes superpuestos o médico igual al paciente. |
| Guardias y recorridos | No se validan días consecutivos, máximos, vacaciones, cobertura, fechas futuras ni correspondencia con turnos. |
| Borrado de personas | El trigger puede encontrar referencias históricas que impidan borrar todo el historial relacionado. |

Estas diferencias deben resolverse en el DDL, procedimientos o interfaces
transaccionales del equipo de base de datos. La aplicación no debe inventar
claves, consultar nombres físicos alternativos silenciosamente ni simular
atomicidad con varias consultas independientes. Ver
[`docs/solicitudes-db.md`](./solicitudes-db.md) para las tareas de integración
pendientes.

## 4. Reglas de interpretación para la aplicación

- Los datos clínicos se consultan siguiendo las claves y relaciones del modelo,
  no mediante nombres inferidos desde el frontend.
- El médico autor de un comentario se obtiene por
  `REGISTRA -> RECORRIDO -> MEDICO -> PERSONA`; no se usa el médico principal de
  la internación.
- Una internación existente sin comentarios devuelve una colección vacía; no
  representa una entidad inexistente.
- Las camas se identifican por (`nro_habitacion`, `nro_cama`) y las habitaciones
  por `nro_habitacion`.
- Las operaciones compuestas de ingreso, egreso, asignación o traslado deben
  ejecutarse mediante una interfaz transaccional provista por el equipo de DB.
- Las restricciones de negocio que no estén garantizadas por el DDL deben
  documentarse y validarse en la interfaz responsable, sin ocultar la
  diferencia entre una validación de aplicación y una garantía de base de datos.
