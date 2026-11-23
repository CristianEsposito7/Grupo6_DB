-- Migración aditiva para instancias anteriores al indicador activo.
-- No recrea tablas. Los registros previos quedan activos, como en el DDL vigente.
USE Hospital;
GO
IF COL_LENGTH('dbo.PERSONA', 'activo') IS NULL
    ALTER TABLE dbo.PERSONA ADD activo BIT NOT NULL
        CONSTRAINT DF_PERSONA_activo DEFAULT (1) WITH VALUES;
GO
