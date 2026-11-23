SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.GenerarGuardiasMensuales
    @Anio INT,
    @Mes INT,
    @Reemplazar BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @Anio < 1900 OR @Anio > 9998 OR @Mes < 1 OR @Mes > 12
        THROW 51000, 'Año o mes inválido.', 1;

    DECLARE @Inicio DATE = DATEFROMPARTS(@Anio, @Mes, 1);
    DECLARE @Fin DATE = EOMONTH(@Inicio);
    DECLARE @Dias INT = DAY(@Fin);
    DECLARE @LockResult INT;
    -- Las reglas comparan meses vecinos. Serializar todas las generaciones evita
    -- que dos meses adyacentes ignoren las asignaciones aún no confirmadas del otro.
    DECLARE @Resource NVARCHAR(255) = N'Hospital_Guardias';

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @LockResult = sys.sp_getapplock
            @Resource = @Resource,
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 10000;

        IF @LockResult < 0
            THROW 51001, 'No se pudo bloquear la generación de guardias para ese mes.', 1;

        CREATE TABLE #Calendario
        (
            fecha DATE NOT NULL PRIMARY KEY
        );

        DECLARE @Fecha DATE = @Inicio;
        WHILE @Fecha <= @Fin
        BEGIN
            INSERT INTO #Calendario (fecha) VALUES (@Fecha);
            SET @Fecha = DATEADD(DAY, 1, @Fecha);
        END;

        CREATE TABLE #Franjas
        (
            nro_franja TINYINT NOT NULL PRIMARY KEY,
            hora_inicio TIME(0) NOT NULL,
            hora_fin TIME(0) NOT NULL
        );

        INSERT INTO #Franjas (nro_franja, hora_inicio, hora_fin)
        VALUES
            (1, '00:00:00', '07:59:59'),
            (2, '08:00:00', '15:59:59'),
            (3, '16:00:00', '23:59:59');

        IF NOT EXISTS (SELECT 1 FROM dbo.ESPECIALIDAD)
            THROW 51002, 'No hay especialidades cargadas; no se puede generar la cobertura.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.TURNO t
            WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
              AND NOT EXISTS
              (
                  SELECT 1
                  FROM #Franjas f
                  WHERE f.hora_inicio = t.hora_inicio_turno
                    AND f.hora_fin = t.hora_fin_turno
              )
        )
            THROW 51003, 'El mes contiene turnos con horarios distintos de las tres franjas definidas. No se modificó el calendario.', 1;

        IF EXISTS
        (
            SELECT t.fecha_turno, t.hora_inicio_turno, t.hora_fin_turno
            FROM dbo.TURNO t
            WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
            GROUP BY t.fecha_turno, t.hora_inicio_turno, t.hora_fin_turno
            HAVING COUNT(*) > 1
        )
            THROW 51004, 'Hay turnos duplicados para una misma fecha y franja.', 1;

        IF @Reemplazar = 0 AND EXISTS
        (
            SELECT 1
            FROM dbo.HACE_GUARDIA_EN h
            INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
            WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
        )
            THROW 51005, 'El mes ya tiene asignaciones. Use @Reemplazar = 1 solo si desea regenerarlas.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.RECORRIDO r
            INNER JOIN dbo.RONDA ro ON ro.cod_ronda = r.cod_ronda
            INNER JOIN dbo.TURNO t ON t.id_turno = ro.id_turno
            WHERE t.fecha_turno BETWEEN @Inicio AND @Fin
        )
            THROW 51006, 'No se pueden generar o reemplazar asignaciones de un mes que ya tiene recorridos registrados.', 1;

        IF @Reemplazar = 1
        BEGIN
            DELETE h
            FROM dbo.HACE_GUARDIA_EN h
            INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
            WHERE t.fecha_turno BETWEEN @Inicio AND @Fin;
        END;

        -- Crea los turnos que falten, conservando los que ya coincidan con las franjas.
        INSERT INTO dbo.TURNO (fecha_turno, hora_inicio_turno, hora_fin_turno)
        SELECT c.fecha, f.hora_inicio, f.hora_fin
        FROM #Calendario c
        CROSS JOIN #Franjas f
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dbo.TURNO t
            WHERE t.fecha_turno = c.fecha
              AND t.hora_inicio_turno = f.hora_inicio
              AND t.hora_fin_turno = f.hora_fin
        );

        CREATE TABLE #Turnos
        (
            fecha DATE NOT NULL,
            nro_franja TINYINT NOT NULL,
            id_turno INT NOT NULL,
            PRIMARY KEY (fecha, nro_franja),
            UNIQUE (id_turno)
        );

        INSERT INTO #Turnos (fecha, nro_franja, id_turno)
        SELECT c.fecha, f.nro_franja, t.id_turno
        FROM #Calendario c
        CROSS JOIN #Franjas f
        INNER JOIN dbo.TURNO t
            ON t.fecha_turno = c.fecha
           AND t.hora_inicio_turno = f.hora_inicio
           AND t.hora_fin_turno = f.hora_fin;

        IF EXISTS
        (
            SELECT c.fecha
            FROM #Calendario c
            LEFT JOIN #Turnos t ON t.fecha = c.fecha
            GROUP BY c.fecha
            HAVING COUNT(t.id_turno) <> 3
        )
            THROW 51007, 'No se pudieron materializar exactamente tres turnos por día.', 1;

        CREATE TABLE #Disponibilidad
        (
            matricula SMALLINT NOT NULL,
            id_especialidad TINYINT NOT NULL,
            fecha DATE NOT NULL,
            PRIMARY KEY (matricula, id_especialidad, fecha)
        );

        -- Días en los que cada médico puede trabajar la especialidad.
        -- Las asignaciones externas al mes se consideran en los límites del calendario.
        INSERT INTO #Disponibilidad (matricula, id_especialidad, fecha)
        SELECT se.matricula, se.id_especialidad, c.fecha
        FROM dbo.SE_ESPECIALIZA se
        INNER JOIN dbo.MEDICO m ON m.matricula = se.matricula
        INNER JOIN dbo.PERSONA p ON p.tipo_doc = m.tipo_doc AND p.nro_doc = m.nro_doc
        CROSS JOIN #Calendario c
        WHERE se.hace_guardia = 1
          AND p.activo = 1
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.PERIODO_DE_VACACIONES v
              WHERE v.matricula = se.matricula
                AND c.fecha BETWEEN v.fecha_inicio_vac AND v.fecha_fin_vac
          )
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.HACE_GUARDIA_EN h
              INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
              WHERE h.matricula = se.matricula
                AND t.fecha_turno = DATEADD(DAY, -1, c.fecha)
                AND t.fecha_turno NOT BETWEEN @Inicio AND @Fin
          )
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.HACE_GUARDIA_EN h
              INNER JOIN dbo.TURNO t ON t.id_turno = h.id_turno
              WHERE h.matricula = se.matricula
                AND t.fecha_turno = DATEADD(DAY, 1, c.fecha)
                AND t.fecha_turno NOT BETWEEN @Inicio AND @Fin
          );

        CREATE TABLE #Capacidad
        (
            matricula SMALLINT NOT NULL,
            id_especialidad TINYINT NOT NULL,
            dias_disponibles INT NOT NULL,
            capacidad_sin_consecutivos INT NOT NULL,
            capacidad_mensual INT NOT NULL,
            PRIMARY KEY (matricula, id_especialidad)
        );

        ;WITH DiasNumerados AS
        (
            SELECT d.matricula, d.id_especialidad, d.fecha,
                   DATEDIFF(DAY, @Inicio, d.fecha)
                     - ROW_NUMBER() OVER (PARTITION BY d.matricula, d.id_especialidad ORDER BY d.fecha) AS grupo
            FROM #Disponibilidad d
        ),
        Rachas AS
        (
            SELECT matricula, id_especialidad, grupo, COUNT(*) AS longitud
            FROM DiasNumerados
            GROUP BY matricula, id_especialidad, grupo
        ),
        CapacidadRacha AS
        (
            SELECT matricula, id_especialidad,
                   SUM((longitud + 1) / 2) AS capacidad_sin_consecutivos
            FROM Rachas
            GROUP BY matricula, id_especialidad
        ),
        DiasDisponibles AS
        (
            SELECT matricula, id_especialidad, COUNT(*) AS dias_disponibles
            FROM #Disponibilidad
            GROUP BY matricula, id_especialidad
        )
        INSERT INTO #Capacidad (matricula, id_especialidad, dias_disponibles, capacidad_sin_consecutivos, capacidad_mensual)
        SELECT dd.matricula, dd.id_especialidad, dd.dias_disponibles,
               cr.capacidad_sin_consecutivos,
               CASE
                   WHEN m.max_guardias IS NULL THEN cr.capacidad_sin_consecutivos
                   WHEN m.max_guardias < cr.capacidad_sin_consecutivos THEN m.max_guardias
                   ELSE cr.capacidad_sin_consecutivos
               END
        FROM DiasDisponibles dd
        INNER JOIN CapacidadRacha cr
            ON cr.matricula = dd.matricula AND cr.id_especialidad = dd.id_especialidad
        INNER JOIN dbo.MEDICO m ON m.matricula = dd.matricula;

        -- Chequeos necesarios de capacidad: cobertura diaria, dos días consecutivos
        -- y capacidad mensual agregada por especialidad.
        IF EXISTS
        (
            SELECT c.fecha, e.id_especialidad
            FROM #Calendario c
            CROSS JOIN dbo.ESPECIALIDAD e
            WHERE
            (
                SELECT COUNT(*)
                FROM #Disponibilidad d
                WHERE d.fecha = c.fecha AND d.id_especialidad = e.id_especialidad
            ) < 3
        )
            THROW 51008, 'Hay fechas con menos de tres médicos disponibles para una especialidad.', 1;

        IF EXISTS
        (
            SELECT c.fecha, e.id_especialidad
            FROM #Calendario c
            CROSS JOIN dbo.ESPECIALIDAD e
            WHERE c.fecha < @Fin
              AND
              (
                  (SELECT COUNT(*) FROM #Disponibilidad d
                   WHERE d.fecha = c.fecha AND d.id_especialidad = e.id_especialidad) < 3
                  OR
                  (SELECT COUNT(*) FROM #Disponibilidad d
                   WHERE d.fecha = DATEADD(DAY, 1, c.fecha) AND d.id_especialidad = e.id_especialidad) < 3
                  OR
                  (SELECT COUNT(DISTINCT d.matricula) FROM #Disponibilidad d
                   WHERE d.id_especialidad = e.id_especialidad
                     AND d.fecha IN (c.fecha, DATEADD(DAY, 1, c.fecha))) < 6
              )
        )
            THROW 51009, 'No hay suficientes médicos para cubrir dos días consecutivos sin repetir guardias.', 1;

        IF EXISTS
        (
            SELECT e.id_especialidad
            FROM dbo.ESPECIALIDAD e
            LEFT JOIN #Capacidad cp ON cp.id_especialidad = e.id_especialidad
            GROUP BY e.id_especialidad
            HAVING COALESCE(SUM(cp.capacidad_mensual), 0) < @Dias * 3
        )
            THROW 51010, 'La capacidad mensual agregada de una especialidad no alcanza para cubrir todos los turnos.', 1;

        CREATE TABLE #Slots
        (
            id_slot INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
            fecha DATE NOT NULL,
            nro_franja TINYINT NOT NULL,
            id_especialidad TINYINT NOT NULL,
            id_turno INT NOT NULL,
            matricula SMALLINT NULL,
            UNIQUE (fecha, nro_franja, id_especialidad)
        );

        INSERT INTO #Slots (fecha, nro_franja, id_especialidad, id_turno)
        SELECT t.fecha, t.nro_franja, e.id_especialidad, t.id_turno
        FROM #Turnos t
        CROSS JOIN dbo.ESPECIALIDAD e;

        CREATE TABLE #Candidatos
        (
            matricula SMALLINT NOT NULL PRIMARY KEY,
            guardias_especialidad INT NOT NULL,
            guardias_totales INT NOT NULL,
            dias_disponibles INT NOT NULL,
            capacidad_mensual INT NOT NULL,
            disponible_manana BIT NOT NULL,
            max_guardias TINYINT NULL
        );

        DECLARE @IdSlot INT, @FechaSlot DATE, @FranjaSlot TINYINT,
                @EspecialidadSlot TINYINT, @CantidadCandidatos INT,
                @Matricula SMALLINT;

        WHILE EXISTS (SELECT 1 FROM #Slots WHERE matricula IS NULL)
        BEGIN
            -- Selecciona primero el slot que actualmente tiene menos candidatos.
            SELECT TOP (1)
                @IdSlot = s.id_slot,
                @FechaSlot = s.fecha,
                @FranjaSlot = s.nro_franja,
                @EspecialidadSlot = s.id_especialidad,
                @CantidadCandidatos = ca.cantidad
            FROM #Slots s
            CROSS APPLY
            (
                SELECT COUNT(*) AS cantidad
                FROM #Disponibilidad d
                INNER JOIN dbo.MEDICO m ON m.matricula = d.matricula
                INNER JOIN #Capacidad cp ON cp.matricula = d.matricula AND cp.id_especialidad = d.id_especialidad
                WHERE d.fecha = s.fecha
                  AND d.id_especialidad = s.id_especialidad
                  AND (m.max_guardias IS NULL OR
                       (SELECT COUNT(*) FROM #Slots x WHERE x.matricula = d.matricula) < m.max_guardias)
                  AND NOT EXISTS
                  (
                      SELECT 1 FROM #Slots x
                      WHERE x.matricula = d.matricula
                        AND x.fecha BETWEEN DATEADD(DAY, -1, s.fecha) AND DATEADD(DAY, 1, s.fecha)
                  )
            ) ca
            WHERE s.matricula IS NULL
            ORDER BY ca.cantidad ASC, s.fecha ASC, s.nro_franja ASC, s.id_especialidad ASC;

            IF @CantidadCandidatos = 0
                THROW 51011, 'La heurística no encontró candidatos para un slot. Se revirtió la generación completa.', 1;

            DELETE FROM #Candidatos;

            INSERT INTO #Candidatos (matricula, guardias_especialidad, guardias_totales, dias_disponibles, capacidad_mensual, disponible_manana, max_guardias)
            SELECT d.matricula,
                   (SELECT COUNT(*) FROM #Slots x WHERE x.matricula = d.matricula AND x.id_especialidad = @EspecialidadSlot),
                   (SELECT COUNT(*) FROM #Slots x WHERE x.matricula = d.matricula),
                   cp.dias_disponibles,
                   cp.capacidad_mensual,
                   CASE WHEN @FechaSlot < @Fin AND EXISTS
                        (SELECT 1 FROM #Disponibilidad d2
                         WHERE d2.matricula = d.matricula
                           AND d2.id_especialidad = d.id_especialidad
                           AND d2.fecha = DATEADD(DAY, 1, @FechaSlot))
                        THEN 1 ELSE 0 END,
                   m.max_guardias
            FROM #Disponibilidad d
            INNER JOIN dbo.MEDICO m ON m.matricula = d.matricula
            INNER JOIN #Capacidad cp ON cp.matricula = d.matricula AND cp.id_especialidad = d.id_especialidad
            WHERE d.fecha = @FechaSlot
              AND d.id_especialidad = @EspecialidadSlot
              AND (m.max_guardias IS NULL OR
                   (SELECT COUNT(*) FROM #Slots x WHERE x.matricula = d.matricula) < m.max_guardias)
              AND NOT EXISTS
              (
                  SELECT 1 FROM #Slots x
                  WHERE x.matricula = d.matricula
                    AND x.fecha BETWEEN DATEADD(DAY, -1, @FechaSlot) AND DATEADD(DAY, 1, @FechaSlot)
              );

            SELECT TOP (1) @Matricula = c.matricula
            FROM #Candidatos c
            ORDER BY
                c.disponible_manana ASC,
                CASE WHEN c.capacidad_mensual = 0 THEN 1.0
                     ELSE CONVERT(DECIMAL(12,6), c.guardias_especialidad) / c.capacidad_mensual END ASC,
                c.guardias_totales ASC,
                c.dias_disponibles ASC,
                (CONVERT(INT, c.matricula) + DAY(@FechaSlot) + @FranjaSlot + @EspecialidadSlot) % 997 ASC,
                c.matricula ASC;

            IF @Matricula IS NULL
                THROW 51012, 'No se encontró candidato elegible para un turno. Se revirtió la generación.', 1;

            UPDATE #Slots
            SET matricula = @Matricula
            WHERE id_slot = @IdSlot;

            SET @Matricula = NULL;
        END;

        -- Validaciones finales de las reglas antes de persistir.
        IF EXISTS
        (
            SELECT fecha, nro_franja, id_especialidad
            FROM #Slots
            GROUP BY fecha, nro_franja, id_especialidad
            HAVING COUNT(matricula) <> 1
        )
            THROW 51013, 'La propuesta no cubre exactamente una asignación por turno y especialidad.', 1;

        IF EXISTS
        (
            SELECT matricula, fecha
            FROM #Slots
            WHERE matricula IS NOT NULL
            GROUP BY matricula, fecha
            HAVING COUNT(*) > 1
        )
            THROW 51014, 'La propuesta asigna más de una guardia al mismo médico en un día.', 1;

        IF EXISTS
        (
            SELECT a.matricula
            FROM #Slots a
            INNER JOIN #Slots b ON b.matricula = a.matricula AND b.fecha = DATEADD(DAY, 1, a.fecha)
            GROUP BY a.matricula
        )
            THROW 51015, 'La propuesta contiene guardias en días consecutivos.', 1;

        IF EXISTS
        (
            SELECT s.matricula
            FROM #Slots s
            INNER JOIN dbo.PERIODO_DE_VACACIONES v ON v.matricula = s.matricula
            WHERE s.fecha BETWEEN v.fecha_inicio_vac AND v.fecha_fin_vac
        )
            THROW 51016, 'La propuesta contiene guardias dentro de vacaciones.', 1;

        IF EXISTS
        (
            SELECT s.matricula
            FROM #Slots s
            INNER JOIN dbo.MEDICO m ON m.matricula = s.matricula
            GROUP BY s.matricula, m.max_guardias
            HAVING m.max_guardias IS NOT NULL AND COUNT(*) > m.max_guardias
        )
            THROW 51017, 'La propuesta supera el máximo mensual de un médico.', 1;

        INSERT INTO dbo.HACE_GUARDIA_EN (matricula, id_especialidad, id_turno)
        SELECT s.matricula, s.id_especialidad, s.id_turno
        FROM #Slots s;

        -- Resultado detallado de la planificación.
        SELECT s.fecha, s.nro_franja,
               t.hora_inicio_turno, t.hora_fin_turno,
               e.id_especialidad, e.nombre_especialidad,
               s.matricula, p.apellido, p.nombre_persona
        FROM #Slots s
        INNER JOIN dbo.TURNO t ON t.id_turno = s.id_turno
        INNER JOIN dbo.ESPECIALIDAD e ON e.id_especialidad = s.id_especialidad
        INNER JOIN dbo.MEDICO m ON m.matricula = s.matricula
        INNER JOIN dbo.PERSONA p ON p.tipo_doc = m.tipo_doc AND p.nro_doc = m.nro_doc
        ORDER BY s.fecha, s.nro_franja, e.id_especialidad;

        -- Resumen mensual para revisar equidad.
        SELECT s.id_especialidad, e.nombre_especialidad,
               s.matricula, p.apellido, p.nombre_persona,
               COUNT(*) AS cantidad_guardias
        FROM #Slots s
        INNER JOIN dbo.ESPECIALIDAD e ON e.id_especialidad = s.id_especialidad
        INNER JOIN dbo.MEDICO m ON m.matricula = s.matricula
        INNER JOIN dbo.PERSONA p ON p.tipo_doc = m.tipo_doc AND p.nro_doc = m.nro_doc
        GROUP BY s.id_especialidad, e.nombre_especialidad, s.matricula, p.apellido, p.nombre_persona
        ORDER BY s.id_especialidad, cantidad_guardias DESC, s.matricula;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
