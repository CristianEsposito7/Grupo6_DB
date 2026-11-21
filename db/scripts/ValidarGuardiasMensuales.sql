DECLARE @Anio INT = 2027;
DECLARE @Mes INT = 1;
DECLARE @Inicio DATE = DATEFROMPARTS(@Anio, @Mes, 1);
DECLARE @Fin DATE = EOMONTH(@Inicio);

-- 1) Exactamente tres turnos por día.
CREATE TABLE #FechasValidacion (fecha DATE NOT NULL PRIMARY KEY);
DECLARE @FechaValidacion DATE = @Inicio;
WHILE @FechaValidacion <= @Fin
BEGIN
    INSERT INTO #FechasValidacion (fecha) VALUES (@FechaValidacion);
    SET @FechaValidacion = DATEADD(DAY, 1, @FechaValidacion);
END;

IF EXISTS
(
    SELECT c.fecha
    FROM #FechasValidacion c
    LEFT JOIN dbo.TURNO t ON t.fecha_turno = c.fecha
    GROUP BY c.fecha
    HAVING COUNT(t.id_turno) <> 3
)
    THROW 52000, 'Validación fallida: no hay exactamente tres turnos diarios.', 1;

-- 1b) Las franjas deben coincidir con los horarios que usa el planificador.
IF EXISTS
(
    SELECT 1
    FROM dbo.TURNO t
    WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
      AND NOT
      (
          (t.hora_inicio_turno = '00:00:00' AND t.hora_fin_turno = '07:59:59')
          OR (t.hora_inicio_turno = '08:00:00' AND t.hora_fin_turno = '15:59:59')
          OR (t.hora_inicio_turno = '16:00:00' AND t.hora_fin_turno = '23:59:59')
      )
)
    THROW 52007, 'Validación fallida: hay franjas horarias fuera del calendario definido.', 1;

-- 2) Cada turno debe tener exactamente un médico por especialidad.
IF EXISTS
(
    SELECT t.id_turno, e.id_especialidad
    FROM dbo.TURNO t
    CROSS JOIN dbo.ESPECIALIDAD e
    LEFT JOIN dbo.HACE_GUARDIA_EN h
        ON h.id_turno = t.id_turno AND h.id_especialidad = e.id_especialidad
    WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
    GROUP BY t.id_turno, e.id_especialidad
    HAVING COUNT(h.matricula) <> 1
)
    THROW 52001, 'Validación fallida: cobertura incompleta o duplicada por turno/especialidad.', 1;

-- 3) Todos los asignados deben estar activos y habilitados para la especialidad.
IF EXISTS
(
    SELECT 1
    FROM dbo.HACE_GUARDIA_EN h
    INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
    INNER JOIN dbo.MEDICO m ON m.matricula = h.matricula
    INNER JOIN dbo.PERSONA p ON p.tipo_doc = m.tipo_doc AND p.nro_doc = m.nro_doc
    LEFT JOIN dbo.SE_ESPECIALIZA se
        ON se.matricula = h.matricula AND se.id_especialidad = h.id_especialidad
    WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
      AND (p.activo <> 1 OR se.hace_guardia <> 1 OR se.matricula IS NULL)
)
    THROW 52002, 'Validación fallida: médico inactivo o no habilitado para la especialidad.', 1;

-- 4) No más de una guardia por médico/día.
IF EXISTS
(
    SELECT h.matricula, t.fecha_turno
    FROM dbo.HACE_GUARDIA_EN h
    INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
    WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
    GROUP BY h.matricula, t.fecha_turno
    HAVING COUNT(*) > 1
)
    THROW 52003, 'Validación fallida: un médico tiene más de una guardia en el mismo día.', 1;

-- 5) No guardias en días consecutivos, incluso en los límites del mes.
IF EXISTS
(
    SELECT 1
    FROM dbo.HACE_GUARDIA_EN h1
    INNER JOIN dbo.TURNO t1 ON t1.id_turno = h1.id_turno
    INNER JOIN dbo.HACE_GUARDIA_EN h2 ON h2.matricula = h1.matricula
    INNER JOIN dbo.TURNO t2 ON t2.id_turno = h2.id_turno
        AND t2.fecha_turno = DATEADD(DAY, 1, t1.fecha_turno)
    WHERE t1.fecha_turno BETWEEN DATEADD(DAY, -1, @Inicio) AND @Fin
      AND t2.fecha_turno BETWEEN @Inicio AND DATEADD(DAY, 1, @Fin)
)
    THROW 52004, 'Validación fallida: hay guardias en días consecutivos.', 1;

-- 6) No asignaciones durante vacaciones.
IF EXISTS
(
    SELECT 1
    FROM dbo.HACE_GUARDIA_EN h
    INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
    INNER JOIN dbo.PERIODO_DE_VACACIONES v ON v.matricula = h.matricula
    WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
      AND t.fecha_turno BETWEEN v.fecha_inicio_vac AND v.fecha_fin_vac
)
    THROW 52005, 'Validación fallida: hay médicos asignados durante sus vacaciones.', 1;

-- 7) No superar max_guardias mensual (NULL se interpreta sin límite).
IF EXISTS
(
    SELECT h.matricula, m.max_guardias
    FROM dbo.HACE_GUARDIA_EN h
    INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
    INNER JOIN dbo.MEDICO m ON m.matricula = h.matricula
    WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
    GROUP BY h.matricula, m.max_guardias
    HAVING m.max_guardias IS NOT NULL AND COUNT(*) > m.max_guardias
)
    THROW 52006, 'Validación fallida: se excedió max_guardias mensual.', 1;

PRINT 'Validación OK: calendario, cobertura, habilitación, vacaciones, máximos y días consecutivos.';
GO
