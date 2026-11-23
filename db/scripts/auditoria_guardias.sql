
-- Auditoria de usuarios que modifican datos que afectan la asignación de guardias.
-- Tablas auditadas:
--          MEDICO(max_guardias)
--          SE_ESPECIALIZA(hace_guardia)
--          PERIODO_DE_VACACIONES
--          TURNO
--          HACE_GUARDIA_EN

-- Se registra: tabla, operación (Insert, Update, Delete), clave de la fila, 
-- valores anteriores y nuevos, usuario, equipo y fecha/hora.
-- ===================================================
USE Hospital;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

--1. Tabla de auditoria
IF OBJECT_ID(N'dbo.AUDITORIA_GUARDIAS', N'U') IS NULL
BEGIN
CREATE TABLE dbo.AUDITORIA_GUARDIAS(
    id_auditoria INT IDENTITY(1,1) NOT NULL,
    tabla_afectada VARCHAR(30) NOT NULL,
    operacion CHAR(1) NOT NULL CHECK(operacion IN('I','U','D')),
    clave VARCHAR(100) NOT NULL,
    valores_anteriores VARCHAR(200) NULL, --null en los insert
    valores_nuevos VARCHAR(200) NULL, --null en los delete
    usuario NVARCHAR(128) NOT NULL,
    equipo VARCHAR(100) NULL DEFAULT HOST_NAME(),
    fecha_hora DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_AUDITORIA_GUARDIAS PRIMARY KEY (id_auditoria)
);
END;

-- La aplicación fija usuario_web desde la sesión firmada, en el mismo batch
-- que realiza el cambio. SSMS y procesos sin sesión web conservan el login SQL.
-- Migración reejecutable: preservar todas las filas de una instalación anterior.
DECLARE @DefaultUsuario SYSNAME;
SELECT @DefaultUsuario = dc.name
FROM sys.default_constraints dc
JOIN sys.columns c ON c.object_id = dc.parent_object_id AND c.column_id = dc.parent_column_id
WHERE dc.parent_object_id = OBJECT_ID(N'dbo.AUDITORIA_GUARDIAS') AND c.name = N'usuario';
IF @DefaultUsuario IS NOT NULL
BEGIN
    DECLARE @SqlDefault NVARCHAR(MAX) = N'ALTER TABLE dbo.AUDITORIA_GUARDIAS DROP CONSTRAINT ' + QUOTENAME(@DefaultUsuario);
    EXEC sys.sp_executesql @SqlDefault;
END;
ALTER TABLE dbo.AUDITORIA_GUARDIAS ALTER COLUMN usuario NVARCHAR(128) NOT NULL;
ALTER TABLE dbo.AUDITORIA_GUARDIAS ADD CONSTRAINT DF_AUDITORIA_GUARDIAS_usuario
    DEFAULT (COALESCE(CONVERT(NVARCHAR(128), SESSION_CONTEXT(N'usuario_web')), SUSER_SNAME())) FOR usuario;
GO

CREATE OR ALTER TRIGGER dbo.trg_aud_proteger ON dbo.AUDITORIA_GUARDIAS
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    THROW 50020, 'La tabla de auditoría no admite modificaciones ni borrados.',1;
END;
GO

--2. MEDICO: solo registro cambios del atributo max_guardias
CREATE OR ALTER TRIGGER dbo.trg_aud_medico ON dbo.MEDICO
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AUDITORIA_GUARDIAS(tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
    SELECT 'MEDICO',
        CASE 
            WHEN d.matricula IS NULL THEN 'I' 
            WHEN i.matricula IS NULL THEN 'D' 
            ELSE 'U' 
        END,
        CONCAT ('matricula=', COALESCE(i.matricula, d.matricula)),
        CASE 
            WHEN d.matricula IS NULL THEN NULL 
            ELSE CONCAT('max_guardias=', COALESCE(CONVERT(VARCHAR(3), d.max_guardias), 'NULL'))
        END,
        CASE 
            WHEN i.matricula IS NULL THEN NULL 
            ELSE CONCAT('max_guardias=', COALESCE(CONVERT(VARCHAR(3), i.max_guardias), 'NULL'))
        END

        FROM inserted i
        FULL OUTER JOIN deleted d ON d.matricula=i.matricula
        WHERE d.matricula IS NULL 
            OR i.matricula IS NULL 
            OR (d.max_guardias <> i.max_guardias)
            OR (d.max_guardias IS NULL AND i.max_guardias IS NOT NULL)
            OR (d.max_guardias IS NOT NULL AND i.max_guardias IS NULL);
END;
GO


--3. SE_ESPECIALIZA: solo para hace_guardia
CREATE OR ALTER TRIGGER dbo.trg_aud_se_especializa ON dbo.SE_ESPECIALIZA
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AUDITORIA_GUARDIAS(tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
    SELECT 'SE_ESPECIALIZA',
        CASE 
            WHEN d.matricula IS NULL THEN 'I' 
            WHEN i.matricula IS NULL THEN 'D' ELSE 'U' 
        END,
        CONCAT('matricula=', COALESCE(i.matricula,d.matricula),'; id_especialidad=', COALESCE(i.id_especialidad, d.id_especialidad)),
        CASE 
            WHEN d.matricula IS NULL THEN NULL 
            ELSE CONCAT('hace_guardia=', d.hace_guardia)
        END,
        CASE 
            WHEN i.matricula IS NULL THEN NULL 
            ELSE CONCAT('hace_guardia=', i.hace_guardia)
        END 
        
        FROM inserted i
        FULL OUTER JOIN deleted d
            ON d.matricula = i.matricula AND d.id_especialidad=i.id_especialidad
        WHERE d.matricula IS NULL OR i.matricula IS NULL OR d.hace_guardia <> i.hace_guardia;
END;
GO 

--4. PERIODO_DE_VACACIONES
CREATE OR ALTER TRIGGER dbo.trg_aud_vacaciones ON dbo.PERIODO_DE_VACACIONES
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AUDITORIA_GUARDIAS (tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
    SELECT 'PERIODO_DE_VACACIONES',
        CASE 
            WHEN d.matricula IS NULL THEN 'I' 
            WHEN i.matricula IS NULL THEN 'D' ELSE 'U'
        END,
        CONCAT('matricula=', COALESCE(i.matricula,d.matricula),'; nro_vacacion=', COALESCE(i.nro_vacacion, d.nro_vacacion)),
        
        CASE 
            WHEN d.matricula IS NULL THEN NULL
            ELSE CONCAT('fecha_inicio_vac=',d.fecha_inicio_vac,'; fecha_fin_vac=',d.fecha_fin_vac) 
        END,
        CASE WHEN i.matricula IS NULL THEN NULL
            ELSE CONCAT('fecha_inicio_vac=', i.fecha_inicio_vac,'; fecha_fin_vac=',i.fecha_fin_vac)
        END

        FROM inserted i
        FULL OUTER JOIN deleted d
            ON d.matricula=i.matricula AND d.nro_vacacion=i.nro_vacacion
        WHERE d.matricula IS NULL OR i.matricula IS NULL OR d.fecha_inicio_vac<>i.fecha_inicio_vac OR d.fecha_fin_vac<>i.fecha_fin_vac;
END;
GO


--5. TURNO
CREATE OR ALTER TRIGGER dbo.trg_aud_turno ON dbo.TURNO
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AUDITORIA_GUARDIAS (tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
    SELECT 'TURNO',
        CASE 
            WHEN d.id_turno IS NULL THEN 'I' 
            WHEN i.id_turno IS NULL THEN 'D' ELSE 'U' 
        END,
        CONCAT('id_turno=', COALESCE(i.id_turno,d.id_turno)),
        
        CASE WHEN d.id_turno IS NULL THEN NULL
            ELSE CONCAT('fecha_turno=',d.fecha_turno,'; hora_inicio_turno=',d.hora_inicio_turno,'; hora_fin_turno=',d.hora_fin_turno) 
        END,
        CASE WHEN i.id_turno IS NULL THEN NULL
            ELSE CONCAT('fecha_turno=',i.fecha_turno,'; hora_inicio_turno=',i.hora_inicio_turno,'; hora_fin_turno=',i.hora_fin_turno) 
        END

        FROM inserted i
        FULL OUTER JOIN deleted d ON d.id_turno=i.id_turno
        WHERE d.id_turno IS NULL OR i.id_turno IS NULL OR d.fecha_turno<>i.fecha_turno OR d.hora_inicio_turno<>i.hora_inicio_turno OR d.hora_fin_turno<>i.hora_fin_turno;
END;
GO

--6. HACE_GUARDIA_EN    
CREATE OR ALTER TRIGGER dbo.trg_aud_hace_guardia ON dbo.HACE_GUARDIA_EN
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AUDITORIA_GUARDIAS (tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
    SELECT 'HACE_GUARDIA_EN',
        CASE 
            WHEN d.matricula IS NULL THEN 'I' 
            WHEN i.matricula IS NULL THEN 'D'
            ELSE 'U'
        END,
        CONCAT('matricula=', COALESCE(i.matricula,d.matricula),
            '; id_especialidad=', COALESCE(i.id_especialidad, d.id_especialidad),
            '; id_turno=', COALESCE(i.id_turno, d.id_turno)),
        
        CASE
            WHEN d.matricula IS NULL THEN NULL
            ELSE CONCAT('matricula=',d.matricula,'; id_especialidad=', d.id_especialidad,', id_turno=', d.id_turno)
        END,

        CASE
            WHEN i.matricula IS NULL THEN NULL
            ELSE CONCAT('matricula=',i.matricula,'; id_especialidad=', i.id_especialidad,', id_turno=', i.id_turno)
        END

        FROM inserted i
        FULL OUTER JOIN deleted d ON d.matricula=i.matricula AND d.id_especialidad=i.id_especialidad AND d.id_turno=i.id_turno
        WHERE d.matricula IS NULL OR i.matricula IS NULL;
END;
GO
