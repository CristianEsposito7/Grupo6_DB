USE Hospital;


GO
CREATE OR ALTER PROCEDURE dbo.TrasladarPaciente
@id_int INT, @nueva_habitacion SMALLINT, @nueva_cama TINYINT, @fecha DATE, @hora TIME (0)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- 1. Verificar que la internación esté activa
        SELECT 1 AS ok
        FROM   INTERNACION AS i
               INNER JOIN
               ASIGNADO_A AS aa
               ON aa.id_int = i.id_int
               INNER JOIN
               CAMA AS c
               ON c.nro_habitacion = aa.nro_habitacion
                  AND c.nro_cama = aa.nro_cama
        WHERE  i.id_int = @id_int
               AND i.fecha_fin_int IS NULL
               AND c.estado_cama = 'Ocupada';
        IF @@ROWCOUNT = 0
            BEGIN
                RAISERROR ('La internación no está activa o la cama no está ocupada.', 16, 1);
                ROLLBACK;
                RETURN;
            END
        -- 2. Bloquear y verificar la cama destino y 4. Cambiar la cama destino a 'Ocupada'
        --    No debe poder ser ocupada simultáneamente por otra sesión
        UPDATE CAMA
        SET    estado_cama = 'Ocupada'
        WHERE  nro_habitacion = @nueva_habitacion
               AND nro_cama = @nueva_cama
               AND estado_cama = 'Libre';
        IF @@ROWCOUNT = 0
            BEGIN
                RAISERROR ('La cama destino no está libre.', 16, 1);
                ROLLBACK;
                RETURN;
            END
        -- 3. Liberar la cama anterior
        UPDATE CAMA
        SET    estado_cama = 'Libre'
        WHERE  nro_habitacion = (SELECT nro_habitacion
                                 FROM   ASIGNADO_A
                                 WHERE  id_int = @id_int)
               AND nro_cama = (SELECT nro_cama
                               FROM   ASIGNADO_A
                               WHERE  id_int = @id_int)
               AND estado_cama = 'Ocupada';
        -- 5. Registrar la asignación en ASIGNADO_A
        INSERT  INTO ASIGNADO_A (
            id_int,
            nro_habitacion,
            nro_cama,
            fecha_asignacion,
            hora_asignacion
        )
        VALUES                  (@id_int, @nueva_habitacion, @nueva_cama, @fecha, @hora);
        COMMIT TRANSACTION;
        SELECT 1 AS ok;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK;
        THROW;
    END CATCH
END