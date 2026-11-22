# Revisión del esquema Hospital y población de prueba

Fecha de revisión: 2026-11-03. Fuente: `CREATE DATABASE Hospital;.sql` en su versión actual. Referencias: decisiones del usuario recogidas en `estado-implementacion-app.md` y modelo de referencia de `app/CODEX_IMPLEMENTACION_SISTEMA_INTERNACIONES_v2.md`. No se dispuso de los PDF ni se ejecutó el DDL en SQL Server.

## Resultado

El archivo es parcialmente consistente con la documentación. Contiene las 18 tablas y sus relaciones principales, pero aún no refleja todas las decisiones funcionales confirmadas. No se modificó el archivo de creación.

### Diferencias con decisiones confirmadas

| Ubicación en el SQL | Documentación vigente | Estado real y efecto |
| --- | --- | --- |
| `MEDICO.fecha_de_ingreso`, línea 33 | Usar `fecha_ingreso` | El nombre físico sigue siendo distinto; una consulta que use `fecha_ingreso` fallará contra este script |
| `HABITACION.nro_habitacion`, línea 49 | Número mayor que cero | El CHECK `>= 0` admite habitación 0 |
| `CAMA.nro_cama`, línea 60 | Número mayor que cero | TINYINT admite 0 y no hay CHECK que lo excluya |
| `TURNO.horas_turno`, línea 130 | Horas distintas y turnos que pueden cruzar medianoche | El CHECK `fin >= inicio` admite duración cero y rechaza, por ejemplo, 22:00 → 06:00 |

Estas cuatro diferencias requieren que el equipo actualice el esquema cuando corresponda. El seed entregado usa el nombre físico actual y no intenta saltar restricciones para introducir turnos nocturnos.

### Puntos que ya coinciden

- `RONDA.dia_sem` ahora es `CHAR(2)` y admite los siete códigos acordados: la inconsistencia de longitud anterior está corregida.
- `HABITACION.id_sector` ahora declara `NOT NULL`: el problema de habitaciones sin sector está corregido.
- `INTERNACION.matricula` no es obligatoria: permite representar la internación sin médico principal acordada.
- El número de vacaciones usa `IDENTITY(0,1)`: cero es compatible con la decisión actual.
- El CHECK de fechas de internación permite fin NULL y exige fin no anterior al inicio; vacaciones exige fin posterior al inicio.
- `COMENTARIO` y `REGISTRA` permiten internaciones sin comentarios. La fecha y el autor se obtienen mediante `REGISTRA → RECORRIDO → MEDICO → PERSONA`; no hay fecha propia del comentario.

### Garantías que el DDL no implementa por sí solo

1. **Identidad del médico y del paciente internado:** `MEDICO.nro_doc` e `INTERNACION.nro_doc` no declaran NOT NULL y no forman parte de sus PK. Por tanto, el script no garantiza una referencia completa a PERSONA/PACIENTE. Esto es distinto de permitir médico principal NULL, que sí está autorizado. En PACIENTE, el documento sí queda obligado por la PK compuesta.
2. **Día obligatorio de ronda:** `RONDA.dia_sem` no declara NOT NULL. Su CHECK de valores no basta por sí solo para exigir un día informado. Falta definir explícitamente su obligatoriedad en el esquema final.
3. **Claves candidatas del modelo de referencia:** el apartado 3 del plan menciona unicidad de CUIL/CUIT y documento del médico, y una clave candidata adicional de ASIGNADO_A. No aparecen restricciones UNIQUE para ellas. Se registra la diferencia con ese modelo, sin inventar nuevas claves ni agregarlas automáticamente.
4. **Coherencia de PERSONA.es_paciente:** no hay una garantía entre el indicador y la existencia de la fila de PACIENTE.
5. **Internaciones y asignaciones:** no se garantiza que médico y paciente sean personas distintas, que las asignaciones estén dentro de la internación ni que una cama tenga un solo ocupante. El estado actual de CAMA tampoco se mantiene mediante interfaces de ocupación presentes en este archivo.
6. **Guardias:** el DDL no impone días no consecutivos, máximos mensuales, vacaciones, tres turnos diarios ni cobertura por especialidad. Se agregó un procedimiento planificador (`dbo.GenerarGuardiasMensuales`) que valida estas reglas al generar la propuesta; no reemplaza constraints permanentes ni implementa auditoría.
7. **Recorridos:** no hay restricción que impida fechas futuras, que compruebe correspondencia de fecha/hora con la ronda/turno o que asegure que el autor estaba de guardia. El modelo de ronda recurrente frente a turno fechado sigue pendiente de definición.
8. **Borrado de personas:** el trigger intenta borrar sus filas de médico y paciente. Puede encontrar referencias que impidan el borrado, por ejemplo comentarios que referencian recorridos del médico mediante `REGISTRA.id_recorrido`, cuyo FK no tiene cascada de borrado. No debe asumirse que el trigger elimina todo historial relacionado. No se probó su ejecución.

Las consideraciones sobre NULL y CHECK se apoyan en la [documentación de Microsoft sobre CHECK](https://learn.microsoft.com/en-us/sql/relational-databases/tables/unique-constraints-and-check-constraints) y sobre [claves foráneas compuestas y NOT NULL](https://learn.microsoft.com/en-us/sql/relational-databases/tables/create-foreign-key-relationships). Las reglas entre varias tablas pueden requerir interfaces del equipo DB; no se propone resolverlas silenciosamente en este incremento.

## Archivos de población entregados

- `scripts/generar_datos_hospital.py`: generador Python sin dependencias externas ni conexión de base de datos.
- `db/seed/poblar_hospital.sql`: T-SQL ya generado, listo para revisar y ejecutar manualmente sobre una base de pruebas con las 18 tablas vacías.
- `scripts/tests/test_generar_datos_hospital.py`: pruebas de datos, correspondencia de columnas, orden de referencias y reproducibilidad del SQL.

El pedido actual autoriza expresamente crear el generador y el seed dentro de `db/seed/`, como excepción al alcance previo de solo lectura de `db/`. No autoriza ejecutar la carga ni modificar el esquema; no se alteraron tablas, constraints, procedimientos, triggers ni migraciones. Tampoco se implementaron transacciones.

### Contenido del conjunto de datos

| Entidad | Cantidad |
| --- | ---: |
| Personas | 32 |
| Pacientes | 15 |
| Médicos | 18 |
| Sectores / habitaciones / camas | 4 / 6 / 18 |
| Internaciones / asignaciones | 15 / 17 |
| Especialidades / especializaciones / vacaciones | 3 / 18 / 18 |
| Turnos / guardias | 93 / 279 |
| Rondas / puntos de control | 93 / 558 |
| Recorridos / comentarios / registros | 6 / 14 / 14 |
| **Total de filas** | **1.221** |

El SQL entregado usa referencia 2026-11-03, semilla 6 y cobertura completa de octubre de 2026. El generador usa siempre el mes anterior a la fecha de referencia. No es un planificador operativo de guardias: la alternancia es un fixture determinista para probar el sistema.

- Nombres de `docs/nombres-propios-ar.txt` y apellidos de `docs/apellidos-es.txt`, preservando tildes y respetando VARCHAR(20). Los nombres no se utilizan para inferir sexo: los datos demográficos también son sintéticos.
- Documentos sintéticos únicos y CUIL con dígito verificador correcto. No se comprueba ni se afirma que esos números estén libres de asignaciones reales; no deben usarse como identidades reales.
- Fotografías binarias PNG de un píxel como marcadores de prueba, con estructura y CRC comprobados.
- Un médico también es paciente, compartiendo una única PERSONA. Todos los pacientes tienen una internación; el médico-paciente no es su propio médico principal y su internación cerrada precede al calendario de guardias.
- Ocho internaciones abiertas y siete cerradas; una abierta no tiene médico principal ni comentarios. No se exige que toda internación tenga comentarios, por decisión del usuario.
- Sector 0 completamente ocupado, otro parcialmente libre, otro con todas sus camas libres y sector Reserva sin habitaciones; permite probar cantidades positivas y cero.
- Habitaciones y camas con numeración positiva discontinua; un traslado temporal y retorno a la misma cama, sin superposición de ocupantes. Los estados actuales coinciden con las asignaciones activas.
- Tres especialidades con seis médicos cada una. Dos equipos alternan días, con un médico por especialidad y franja; no hay días consecutivos, superposición con vacaciones ni más de 16 guardias por médico en el mes.
- Tres franjas por día: 00:00:00–07:59:59, 08:00:00–15:59:59 y 16:00:00–23:59:59. Cubren los valores diarios a precisión TIME(0), sin insertar el cruce de medianoche que el CHECK actual rechaza. **No cubren la prueba de un turno nocturno continuo**; debe agregarse después de corregir el esquema.
- Comentarios durante internaciones abiertas, con autores de guardia, fecha/hora del recorrido dentro del turno y rondas sin habitaciones repetidas. Los puntos de control definen el recorrido previsto; el modelo no almacena visitas individuales por habitación para verificar el salto de habitaciones vacías.

## Cómo usarlo

1. Crear la base y sus tablas por el procedimiento del equipo. El seed no crea la base ni los objetos y presupone esquema `dbo` para el archivo entregado.
2. Abrir `db/seed/poblar_hospital.sql` en SSMS y ejecutar el archivo completo sobre una **base Hospital de pruebas vacía**. Alternativa con autenticación Windows, ajustando servidor:

```powershell
sqlcmd -S "localhost\SQLEXPRESS" -E -d Hospital -b -f 65001 -i "db/seed/poblar_hospital.sql"
```

3. Revisar la tabla de conteos finales. No volver a ejecutar sobre tablas pobladas: el script detecta cualquier fila en las 18 tablas y cancela antes de insertar.

El script no borra datos existentes, no reseedea identidades ni desactiva restricciones. Captura cada ID generado con SCOPE_IDENTITY y usa esos valores en las FK: no presupone que las identidades reales comiencen en cero. Requiere espacio de identidades disponible y una colación que represente los caracteres españoles del diccionario (por ejemplo compatible con Windows-1252 o VARCHAR UTF-8).

No hay una transacción envolvente, manteniendo el límite acordado. Un error durante la carga puede dejar filas parciales; no se debe reintentar ciegamente ni borrar automáticamente. El equipo deberá revisar esa base o preparar otra base de pruebas vacía. `sqlcmd -b` detiene el proceso ante errores.

Para regenerar, desde la raíz del repositorio:

```powershell
python scripts/generar_datos_hospital.py --fecha-referencia 2026-11-03 --semilla 6
python -m unittest discover -s scripts/tests -v
```

Si el equipo renombra la columna del médico según lo acordado:

```powershell
python scripts/generar_datos_hospital.py --fecha-referencia 2026-11-03 --columna-fecha-ingreso fecha_ingreso
```

Esto cambia solamente el seed generado. El generador no corrige el esquema, no detecta automáticamente nombres alternativos y no se conecta a SQL Server. Para otro esquema usar `--esquema nombre`; para otra ruta de salida, `--salida ruta.sql`.

## Verificación y límites

**12 pruebas aprobadas**, incluyendo febrero bisiesto, cambio de año, diccionarios, CUIL, PNG, claves, relaciones, detección de doble ocupación y vacaciones, correspondencia de columnas con el DDL actual y reproducción exacta del archivo entregado. Las comprobaciones de generación también validan cobertura, máximos, días consecutivos, fechas y estado de camas.

No se ejecutaron el DDL ni los INSERT contra SQL Server. Las pruebas Python comprueban el conjunto de datos y su emisión, pero no sustituyen una ejecución real con la colación, permisos, constraints y triggers de la instancia del equipo. No se modificó código Next.js ni se repitieron pruebas frontend ajenas a este cambio.
