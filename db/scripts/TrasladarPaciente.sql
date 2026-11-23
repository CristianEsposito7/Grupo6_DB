SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
USE Hospital;
GO
CREATE OR ALTER PROCEDURE dbo.TrasladarPaciente
    @id_int INT, @nueva_habitacion SMALLINT, @nueva_cama TINYINT
AS
BEGIN
    IF @id_int IS NULL OR @id_int < 0 OR @nueva_habitacion IS NULL
       OR @nueva_habitacion < 1 OR @nueva_cama IS NULL OR @nueva_cama < 1
        THROW 53000, 'Internación, habitación o cama inválidas.', 1;

    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Compartido por ingreso/traslado/egreso: serializa los movimientos.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock
            @Resource = 'Hospital_Movimientos', @LockMode = 'Exclusive',
            @LockOwner = 'Transaction', @LockTimeout = 10000;
        IF @LockResult < 0
            THROW 53001, 'No se pudo bloquear el movimiento. Intentá nuevamente.', 1;

        DECLARE @Inicio DATE;
        SELECT @Inicio = fecha_inicio_int
        FROM dbo.INTERNACION WITH (UPDLOCK, HOLDLOCK)
        WHERE id_int = @id_int AND fecha_fin_int IS NULL;
        IF @Inicio IS NULL
            THROW 53006, 'La internación no existe o ya está cerrada.', 1;
        -- La última asignación es la cama actual; no borrar el historial.
        DECLARE @Habitacion SMALLINT, @Cama TINYINT, @Fecha DATE, @Hora TIME(0);
        SELECT TOP (1) @Habitacion = nro_habitacion, @Cama = nro_cama,
            @Fecha = fecha_asignacion, @Hora = hora_asignacion
        FROM dbo.ASIGNADO_A WITH (UPDLOCK, HOLDLOCK)
        WHERE id_int = @id_int
        ORDER BY fecha_asignacion DESC, hora_asignacion DESC;

        IF @Habitacion IS NULL
            THROW 53007, 'La internación no tiene una cama asignada.', 1;
        IF @Habitacion = @nueva_habitacion AND @Cama = @nueva_cama
            THROW 53008, 'La cama destino es la cama actual.', 1;
        DECLARE @Ahora DATETIME2(0) = SYSDATETIME();
        -- ASIGNADO_A tiene precisión de segundos. No inventar tiempos futuros.
        IF @Fecha > CAST(@Ahora AS DATE) OR
           (@Fecha = CAST(@Ahora AS DATE) AND @Hora >= CAST(@Ahora AS TIME(0)))
            THROW 53009, 'La última asignación es del mismo segundo o del futuro. Esperá antes de trasladar.', 1;
        UPDATE dbo.CAMA WITH (UPDLOCK, HOLDLOCK)
        SET estado_cama = 'Ocupada'
        WHERE nro_habitacion = @nueva_habitacion AND nro_cama = @nueva_cama AND estado_cama = 'Libre';
        IF @@ROWCOUNT <> 1
            THROW 53005, 'La cama destino no existe o no está libre.', 1;

        UPDATE dbo.CAMA WITH (UPDLOCK, HOLDLOCK)
        SET estado_cama = 'Libre'
        WHERE nro_habitacion = @Habitacion AND nro_cama = @Cama AND estado_cama = 'Ocupada';
        IF @@ROWCOUNT <> 1
            THROW 53010, 'El estado de la cama actual no coincide con una cama ocupada.', 1;

        INSERT INTO dbo.ASIGNADO_A (id_int, fecha_asignacion, hora_asignacion, nro_habitacion, nro_cama)
        VALUES (@id_int, CAST(@Ahora AS DATE), CAST(@Ahora AS TIME(0)), @nueva_habitacion, @nueva_cama);

        COMMIT TRANSACTION;
        SELECT @id_int AS idInternacion, 'traslado' AS operacion;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
