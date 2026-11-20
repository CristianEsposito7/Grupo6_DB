USE Hospital;


GO
-- Postcondición: si el paciente no existe en la tabla PERSONA, se lanza un error.
-- Si el paciente no existe en la tabla Paciente, se lanza otro error.
-- Si el paciente existe en la tabla Paciente, se crea una nueva Internación y se asigna al sector correspondiente.
-- Si la cama no está disponible, se lanza un error y se revierte la transacción.
CREATE OR ALTER PROCEDURE dbo.IngresarPaciente
@tipo_doc VARCHAR (3), @dni BIGINT, @nro_habitacion SMALLINT, @nro_cama TINYINT, @matricula SMALLINT
AS
BEGIN
    SET NOCOUNT ON;
    -- Validar si el paciente ya existe en la tabla PERSONA
    IF NOT EXISTS (SELECT 1
                   FROM   PERSONA
                   WHERE  tipo_doc = @tipo_doc
                          AND dni = @dni)
        BEGIN
            RAISERROR ('El paciente no existe en la tabla PERSONA.', 16, 1);
        END
    ELSE
        -- Validar si el paciente ya existe en la tabla PACIENTE
        IF NOT EXISTS (SELECT 1
                       FROM   PACIENTE
                       WHERE  tipo_doc = @tipo_doc
                              AND dni = @dni)
            BEGIN
                RAISERROR ('El paciente no existe en la tabla PACIENTE.', 16, 1);
            END
        ELSE
            -- Crear una nueva Internación
            BEGIN TRY
                BEGIN TRANSACTION;
                DECLARE @id_int AS INT;
                SET @id_int = SCOPE_IDENTITY();
                INSERT  INTO INTERNACION (
                    id_int,
                    fecha_inicio_int,
                    fecha_fin_int,
                    tipo_doc,
                    nro_doc,
                    matricula
                )
                VALUES                   (@id_int, GETDATE(), NULL, @tipo_doc, @dni, @matricula);
                UPDATE CAMA
                SET    estado = 'Ocupada'
                WHERE  nro_habitacion = @nro_habitacion
                       AND nro_cama = @nro_cama
                       AND estado = 'Libre';
                IF @@ROWCOUNT = 0
                    BEGIN
                        RAISERROR ('La cama no está disponible.', 16, 1);
                        ROLLBACK;
                        RETURN;
                    END
                -- Asignar la internación al sector correspondiente
                INSERT  INTO ASIGNADO_A (
                    id_int,
                    fecha_asignacion,
                    hora_asignacion,
                    nro_habitacion,
                    nro_cama
                )
                VALUES                  (@id_int, GETDATE(), CAST (GETDATE() AS TIME), @nro_habitacion, @nro_cama);
                COMMIT TRANSACTION;
            END TRY
            BEGIN CATCH
                ROLLBACK;
                THROW;
            END CATCH
END