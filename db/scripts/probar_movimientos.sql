SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Pruebas sobre Hospital local: fixtures aislados y ROLLBACK al finalizar.
-- IDENTITY puede avanzar aunque los registros se reviertan.
USE Hospital;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.PERSONA WHERE tipo_doc = 'TEST' AND nro_doc = 98999999)
       OR EXISTS (SELECT 1 FROM dbo.HABITACION WHERE nro_habitacion = 32760)
        THROW 54100, 'El espacio de pruebas está ocupado; no se modificó.', 1;
    DECLARE @Sector TINYINT = (SELECT TOP (1) id_sector FROM dbo.SECTOR ORDER BY id_sector);
    IF @Sector IS NULL THROW 54101, 'Falta un sector para probar.', 1;
    INSERT INTO dbo.PERSONA (tipo_doc,nro_doc,nombre_persona,apellido,es_paciente,activo)
    VALUES ('TEST',98999999,'Prueba','Movimiento',1,1);
    INSERT INTO dbo.PACIENTE (tipo_doc,nro_doc,fecha_nacimiento,sexo)
    VALUES ('TEST',98999999,'1990-01-01','F');
    INSERT INTO dbo.HABITACION (nro_habitacion,piso,orientacion,id_sector) VALUES (32760,1,'N',@Sector);
    INSERT INTO dbo.CAMA (nro_habitacion,nro_cama,estado_cama)
    VALUES (32760,1,'Libre'),(32760,2,'Libre'),(32760,3,'Libre');
    EXEC dbo.IngresarPaciente @tipo_doc='TEST', @nro_doc=98999999, @nro_habitacion=32760, @nro_cama=1;
    DECLARE @Id INT = (SELECT id_int FROM dbo.INTERNACION WHERE tipo_doc='TEST' AND nro_doc=98999999);
    IF @Id IS NULL THROW 54102, 'No se creó la internación.', 1;
    WAITFOR DELAY '00:00:01.100';
    EXEC dbo.TrasladarPaciente @id_int=@Id, @nueva_habitacion=32760, @nueva_cama=2;
    WAITFOR DELAY '00:00:01.100';
    EXEC dbo.TrasladarPaciente @id_int=@Id, @nueva_habitacion=32760, @nueva_cama=3;
    IF (SELECT COUNT(*) FROM dbo.ASIGNADO_A WHERE id_int=@Id) <> 3
        THROW 54103, 'No se preservaron las tres asignaciones.', 1;
    IF (SELECT COUNT(*) FROM dbo.CAMA WHERE nro_habitacion=32760 AND estado_cama='Libre') <> 2
        THROW 54104, 'El traslado no liberó las camas anteriores.', 1;
    EXEC dbo.EgresarPaciente @id_int=@Id;
    IF EXISTS (SELECT 1 FROM dbo.CAMA WHERE nro_habitacion=32760 AND estado_cama <> 'Libre')
       OR EXISTS (SELECT 1 FROM dbo.INTERNACION WHERE id_int=@Id AND fecha_fin_int IS NULL)
        THROW 54105, 'El egreso no cerró la internación o no liberó la última cama.', 1;
    IF (SELECT COUNT(*) FROM dbo.PacienteParticular('TEST',98999999)) <> 1
       OR (SELECT COUNT(*) FROM dbo.VistaPacientes WHERE tipo_doc='TEST' AND nro_doc=98999999) <> 1
       OR (SELECT COUNT(*) FROM dbo.VistaDetalleInternacionesPaciente WHERE id_int=@Id) <> 1
        THROW 54106, 'Las vistas no reflejan los movimientos.', 1;
    ROLLBACK TRANSACTION;
    PRINT 'OK: ingreso, dos traslados, historial, egreso y vistas. Datos revertidos.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
