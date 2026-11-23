SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
USE Hospital;
GO
CREATE OR ALTER PROCEDURE dbo.IngresarPaciente
    @tipo_doc VARCHAR(10), @nro_doc INT,
    @nro_habitacion SMALLINT, @nro_cama TINYINT, @matricula SMALLINT = NULL
AS
BEGIN
    IF @tipo_doc IS NULL OR LEN(LTRIM(RTRIM(@tipo_doc))) = 0
       OR @nro_doc IS NULL OR @nro_doc NOT BETWEEN 1000000 AND 99999999
       OR @nro_habitacion IS NULL OR @nro_habitacion < 1
       OR @nro_cama IS NULL OR @nro_cama < 1 OR @matricula < 0
        THROW 53000, 'Documento, habitación, cama o matrícula inválidos.', 1;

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

        IF NOT EXISTS (
            SELECT 1 FROM dbo.PACIENTE pa WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.PERSONA pe WITH (UPDLOCK, HOLDLOCK)
              ON pe.tipo_doc = pa.tipo_doc AND pe.nro_doc = pa.nro_doc
            WHERE pa.tipo_doc = @tipo_doc AND pa.nro_doc = @nro_doc AND pe.activo = 1
        )
            THROW 53002, 'El paciente no existe o está inactivo.', 1;
        IF EXISTS (
            SELECT 1 FROM dbo.INTERNACION WITH (UPDLOCK, HOLDLOCK)
            WHERE tipo_doc = @tipo_doc AND nro_doc = @nro_doc AND fecha_fin_int IS NULL
        )
            THROW 53003, 'El paciente ya tiene una internación abierta.', 1;
        IF @matricula IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM dbo.MEDICO m
            JOIN dbo.PERSONA pe ON pe.tipo_doc = m.tipo_doc AND pe.nro_doc = m.nro_doc
            WHERE m.matricula = @matricula AND pe.activo = 1
              AND NOT (m.tipo_doc = @tipo_doc AND m.nro_doc = @nro_doc)
        )
            THROW 53004, 'El médico no existe, está inactivo o es el propio paciente.', 1;
        UPDATE dbo.CAMA WITH (UPDLOCK, HOLDLOCK)
        SET estado_cama = 'Ocupada'
        WHERE nro_habitacion = @nro_habitacion AND nro_cama = @nro_cama AND estado_cama = 'Libre';
        IF @@ROWCOUNT <> 1
            THROW 53005, 'La cama destino no existe o no está libre.', 1;
        DECLARE @Ahora DATETIME2(0) = SYSDATETIME(), @id_int INT;
        -- id_int es IDENTITY: obtenerlo DESPUÉS de insertar, nunca insertarlo.
        INSERT INTO dbo.INTERNACION (fecha_inicio_int, fecha_fin_int, tipo_doc, nro_doc, matricula)
        VALUES (CAST(@Ahora AS DATE), NULL, @tipo_doc, @nro_doc, @matricula);
        SET @id_int = CONVERT(INT, SCOPE_IDENTITY());
        INSERT INTO dbo.ASIGNADO_A (id_int, fecha_asignacion, hora_asignacion, nro_habitacion, nro_cama)
        VALUES (@id_int, CAST(@Ahora AS DATE), CAST(@Ahora AS TIME(0)), @nro_habitacion, @nro_cama);

        COMMIT TRANSACTION;
        SELECT @id_int AS idInternacion, 'ingreso' AS operacion;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
