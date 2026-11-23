SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
USE Hospital;
GO
CREATE OR ALTER PROCEDURE dbo.EgresarPaciente @id_int INT
AS
BEGIN
    IF @id_int IS NULL OR @id_int < 0 THROW 53000, 'Internación inválida.', 1;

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

        DECLARE @Hoy DATE = CAST(SYSDATETIME() AS DATE);
        IF @Inicio > @Hoy OR @Fecha > @Hoy OR EXISTS (
            SELECT 1 FROM dbo.REGISTRA rg
            JOIN dbo.RECORRIDO re ON re.id_recorrido = rg.id_recorrido
            WHERE rg.id_int = @id_int AND re.fecha_recorrido > @Hoy
        )
            THROW 53011, 'El egreso precede al inicio o a la historia registrada.', 1;
        -- También se permite cerrar una internación que nunca recibió cama.
        IF @Habitacion IS NOT NULL
        BEGIN

        UPDATE dbo.CAMA WITH (UPDLOCK, HOLDLOCK)
        SET estado_cama = 'Libre'
        WHERE nro_habitacion = @Habitacion AND nro_cama = @Cama AND estado_cama = 'Ocupada';
        IF @@ROWCOUNT <> 1
            THROW 53010, 'El estado de la cama actual no coincide con una cama ocupada.', 1;

        END;
        UPDATE dbo.INTERNACION SET fecha_fin_int = @Hoy WHERE id_int = @id_int;

        COMMIT TRANSACTION;
        SELECT @id_int AS idInternacion, 'egreso' AS operacion;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
