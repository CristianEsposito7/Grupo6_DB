SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Mes bisiesto aislado y médicos sintéticos. Toda la prueba se revierte.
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
    IF EXISTS (SELECT 1 FROM dbo.TURNO WHERE fecha_turno BETWEEN '2096-02-01' AND '2096-02-29')
       OR EXISTS (SELECT 1 FROM dbo.PERSONA WHERE tipo_doc='TESTG')
       OR EXISTS (SELECT 1 FROM dbo.MEDICO WHERE matricula BETWEEN 30000 AND 31535)
        THROW 54200, 'El espacio del ensayo de guardias está ocupado.', 1;
    -- Aislar la disponibilidad: seis médicos exclusivos por cada especialidad existente.
    UPDATE dbo.SE_ESPECIALIZA SET hace_guardia=0;
    DECLARE @Especialidad TINYINT, @Numero INT=0, @i INT, @Matricula SMALLINT, @Documento INT;
    DECLARE Especialidades CURSOR LOCAL FAST_FORWARD FOR SELECT id_especialidad FROM dbo.ESPECIALIDAD;
    OPEN Especialidades;
    FETCH NEXT FROM Especialidades INTO @Especialidad;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @i=0;
        WHILE @i<6
        BEGIN
            SET @Matricula=30000+@Numero;
            SET @Documento=98000000+@Numero;
            INSERT INTO dbo.PERSONA(tipo_doc,nro_doc,apellido,nombre_persona,es_paciente,activo)
            VALUES ('TESTG',@Documento,'Guardia','Prueba',0,1);
            INSERT INTO dbo.MEDICO(matricula,cuil_cuit,foto,max_guardias,fecha_de_ingreso,tipo_doc,nro_doc)
            VALUES (@Matricula,CONCAT('20-',@Documento,'-0'),0x01,NULL,'2020-01-01','TESTG',@Documento);
            INSERT INTO dbo.SE_ESPECIALIZA(matricula,id_especialidad,hace_guardia) VALUES(@Matricula,@Especialidad,1);
            SET @Numero+=1; SET @i+=1;
        END;
        FETCH NEXT FROM Especialidades INTO @Especialidad;
    END;
    CLOSE Especialidades; DEALLOCATE Especialidades;
    EXEC dbo.GenerarGuardiasMensuales @Anio=2096,@Mes=2;
    IF (SELECT COUNT(*) FROM dbo.TURNO WHERE fecha_turno BETWEEN '2096-02-01' AND '2096-02-29') <> 87
        THROW 54201, 'Calendario bisiesto incorrecto.', 1;
    IF (SELECT COUNT(*) FROM dbo.HACE_GUARDIA_EN h JOIN dbo.TURNO t ON t.id_turno=h.id_turno
        WHERE t.fecha_turno BETWEEN '2096-02-01' AND '2096-02-29') <> 87*(SELECT COUNT(*) FROM dbo.ESPECIALIDAD)
        THROW 54202, 'Cobertura incorrecta.', 1;
    IF EXISTS (
        SELECT h.matricula,t.fecha_turno FROM dbo.HACE_GUARDIA_EN h JOIN dbo.TURNO t ON t.id_turno=h.id_turno
        WHERE t.fecha_turno BETWEEN '2096-02-01' AND '2096-02-29'
        GROUP BY h.matricula,t.fecha_turno HAVING COUNT(*)>1
    ) THROW 54203, 'Un médico tiene varias guardias en el mismo día.', 1;
    IF EXISTS (
        SELECT 1 FROM dbo.HACE_GUARDIA_EN a JOIN dbo.TURNO ta ON ta.id_turno=a.id_turno
        JOIN dbo.HACE_GUARDIA_EN b ON b.matricula=a.matricula
        JOIN dbo.TURNO tb ON tb.id_turno=b.id_turno AND tb.fecha_turno=DATEADD(DAY,1,ta.fecha_turno)
        WHERE ta.fecha_turno BETWEEN '2096-02-01' AND '2096-02-28'
    ) THROW 54204, 'Hay guardias en días consecutivos.', 1;
    EXEC dbo.GenerarGuardiasMensuales @Anio=2096,@Mes=2,@Reemplazar=1;
    ROLLBACK TRANSACTION;
    PRINT 'OK: generación bisiesta, cobertura, días no consecutivos y reemplazo. Datos revertidos.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
