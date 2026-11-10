USE [Hospital];


GO
CREATE OR ALTER PROCEDURE dbo.EgresarPaciente
@id_int INT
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
        -- 2. Liberar la cama actual y cambiar su estado a 'Libre'
        UPDATE CAMA
        SET    estado_cama = 'Libre'
        WHERE  nro_habitacion = (SELECT nro_habitacion
                                 FROM   ASIGNADO_A
                                 WHERE  id_int = @id_int)
               AND nro_cama = (SELECT nro_cama
                               FROM   ASIGNADO_A
                               WHERE  id_int = @id_int)
               AND estado_cama = 'Ocupada';
        -- 3. Actualizar la fecha de fin de la internación en INTERNACION
        UPDATE INTERNACION
        SET    fecha_fin_int = GETDATE()
        WHERE  id_int = @id_int;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        DECLARE @ErrorMessage AS NVARCHAR (4000) = ERROR_MESSAGE();
        RAISERROR (@ErrorMessage, 16, 1);
    END CATCH
END