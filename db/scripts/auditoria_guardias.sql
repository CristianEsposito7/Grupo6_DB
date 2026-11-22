
-- Auditoria de usuarios que modifican datos que afectan la asignación de guardias.
-- Tablas auditadas:
--          MEDICO(max_guaridas)
--          SE_ESPECIALIZA(hace_guardia)
--          PERIODO_DE_VACACIONES
--          TURNO
--          HACE_GUARDIA_EN

-- Se registra: tabla, operación (Insert, Update, Delete), clave de la fila, 
-- valores anteriores y nuevos, usuario, equipo y fecha/hora.
-- ===================================================
USE Hospital;
GO

--1. Tabla de auditoria
CREATE TABLE AUDITORIA_GUARDIAS(
    id_auditoria INT IDENTITY(1,1) NOT NULL,
    tabla_afectada VARCHAR(30) NOT NULL,
    operacion CHAR(1) NOT NULL CHECK(operacion IN('I','U','D')),
    clave VARCHAR(100) NOT NULL,
    valores_anteriores VARCHAR(200) NULL, --null en los insert
    valores_nuevos VARCHAR(200) NULL, --null en los delete
    usuario VARCHAR(100) NOT NULL DEFAULT SUSER_NAME(),
    equipo VARCHAR(100) NULL DEFAULT HOST_NAME(),
    fecha_hora DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_AUDITORIA_GUARDIAS PRIMARY KEY (id_auditoria)
);
GO

CREATE OR ALTER TRIGGER trg_aud_proteger ON AUDITORIA_GUARDIAS
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    THROW 50020, 'La tabla de auditoría no admite modificaciones ni borrados.',1;
END;
GO

--2. MEDICO: solo registro cambios del atributo max_guardias
CREATE OR ALTER TRIGGER trg_aud_medico ON MEDICO
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO AUDITORIA_GUARDIAS(tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
    SELECT 'MEDICO',
        CASE 
            WHEN d.matricula IS NULL THEN 'I' 
            WHEN i.matricula IS NULL THEN 'D' 
            ELSE 'U' 
        END,
        CONCAT ('matricula=', COALESCE(i.matricula, d.matricula)),
        CASE 
            WHEN d.matricula IS NULL THEN NULL 
            ELSE CONCAT('max_guardias=', d.max_guardias) 
        END,
        CASE 
            WHEN i.matricula IS NULL THEN NULL 
            ELSE CONCAT('max_guardias=',i.max_guardias) 
        END

        FROM inserted i
        FULL OUTER JOIN deleted d ON d.matricula=i.matricula
        WHERE d.matricula IS NULL 
            OR i.matricula IS NULL 
            OR (d.max_guardias <> i.max_guardias);
END;
GO


--3. SE_ESPECIALIZA: solo para hace_guardia
CREATE OR ALTER TRIGGER trg_aud_se_especializa ON SE_ESPECIALIZA
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO AUDITORIA_GUARDIAS(tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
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
CREATE OR ALTER TRIGGER trg_aud_vacaciones ON PERIODO_DE_VACACIONES
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO AUDITORIA_GUARDIAS (tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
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
CREATE OR ALTER TRIGGER trg_aud_turno ON TURNO
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO AUDITORIA_GUARDIAS (tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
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
        WHERE d.id_turno IS NULL OR i.id_turno IS NULL OR d.fecha_turno<>i.fecha_turno OR d.fecha_inicio_turno<>i.fecha_inicio_turno OR d.hora_fin_turno<>i.hora_fin_turno;
END;
GO

--6. HACE_GUARDIA_EN    
CREATE OR ALTER TRIGGER trg_aud_hace_guardia ON HACE_GUARDIA_EN
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO AUDITORIA_GUARDIAS (tabla_afectada, operacion, clave, valores_anteriores, valores_nuevos)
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