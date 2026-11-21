-- =====================================================================
-- Log de auditoria de guardias
-- Requerimiento (area de asignacion de guardias):
--  Auditoria sobre los usuarios que hacen cambios a datos que afectan
--  el proceso de asignacion de guardias.
--
-- Datos auditados (los que influyen en quien hace guardia y cuando):
--  - Hace_Guardia_En   : asignacion de medicos a turnos (guardia)
--  - Medico            : cambios en max_guardias
--  - Periodo_Vacaciones: altas y bajas de vacaciones del medico
--  - Se_Especializa    : cambios en hace_guardia (especialidad que
--                         habilita al medico a hacer guardia)
--
-- Contenido de este archivo: 1) tabla de log  2) triggers
-- Orden de ejecucion: 1) tablas del sistema  2) este archivo
--                     3) vw_auditoria_guardias.sql  4) la consulta
-- =====================================================================

USE Hospital;
GO

-- ---------------------------------------------------------------------
-- 1) TABLA DE LOG
-- Una fila por cada cambio. usuario y fecha_hora se completan solos.
-- Ajustar el tipo de matricula al de la columna en la tabla Medico.
-- ---------------------------------------------------------------------
CREATE TABLE Log_Auditoria_Guardias (
    id_log          INT IDENTITY(1,1)   PRIMARY KEY,
    fecha_hora_log  DATETIME     NOT NULL DEFAULT GETDATE(),
    usuario         VARCHAR(128) NOT NULL DEFAULT SUSER_SNAME(),
    tabla_afectada  VARCHAR(50)  NOT NULL,
        -- Valor	            Qué significa
        -- Hace_Guardia_En      : Se asignó o quitó una guardia a un médico
        -- Medico               : Se cambió el max_guardias de un médico
        -- Periodo_Vacaciones   : Se cargaron o quitaron vacaciones de un médico
        -- Se_Especializa       : Se cambió una especialidad del médico o su hace_guardia
    operacion       CHAR(1)      NOT NULL   CHECK (operacion IN ('I', 'U', 'D')),   -- Insert, Update, Delete
    matricula       INT          NULL,   -- medico involucrado
    id_turno        INT          NULL,   -- guardia (turno) cambiada, si aplica
    detalle         VARCHAR(500) NULL    -- que se cambio (valor anterior / nuevo)
);
GO

-- ---------------------------------------------------------------------
-- 2) TRIGGERS
-- ---------------------------------------------------------------------

-- 2.1) Asignacion de guardias (medico <-> turno)
-- Un UPDATE se registra como una baja (D) de la fila anterior
-- y un alta (I) de la fila nueva.
CREATE TRIGGER trg_aud_hace_guardia_en
ON Hace_Guardia_En
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Log_Auditoria_Guardias
        (tabla_afectada, operacion, matricula, id_turno, detalle)
    SELECT 'Hace_Guardia_En', 'I', matricula, id_turno, 'Guardia asignada'
    FROM inserted;

    INSERT INTO Log_Auditoria_Guardias
        (tabla_afectada, operacion, matricula, id_turno, detalle)
    SELECT 'Hace_Guardia_En', 'D', matricula, id_turno, 'Guardia quitada'
    FROM deleted;
END;
GO

-- 2.2) Cambios en la cantidad maxima de guardias del medico
CREATE TRIGGER trg_aud_medico_max_guardias
ON Medico
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(max_guardias)
    BEGIN
        INSERT INTO Log_Auditoria_Guardias
            (tabla_afectada, operacion, matricula, id_turno, detalle)
        SELECT 'Medico', 'U', i.matricula, NULL,
               'max_guardias: ' + ISNULL(CAST(d.max_guardias AS VARCHAR(10)), 'NULL')
               + ' -> ' + ISNULL(CAST(i.max_guardias AS VARCHAR(10)), 'NULL')
        FROM inserted i
        JOIN deleted d
             ON d.matricula = i.matricula
        WHERE ISNULL(i.max_guardias, -1) <> ISNULL(d.max_guardias, -1);
    END
END;
GO

-- 2.3) Vacaciones del medico (no puede hacer guardia en esas fechas)
CREATE TRIGGER trg_aud_periodo_vacaciones
ON Periodo_Vacaciones
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Log_Auditoria_Guardias
        (tabla_afectada, operacion, matricula, id_turno, detalle)
    SELECT 'Periodo_Vacaciones', 'I', matricula, NULL,
           'Vacaciones cargadas: ' + CONVERT(VARCHAR(10), fecha_inicio_vac, 120)
           + ' a ' + CONVERT(VARCHAR(10), fecha_fin_vac, 120)
    FROM inserted;

    INSERT INTO Log_Auditoria_Guardias
        (tabla_afectada, operacion, matricula, id_turno, detalle)
    SELECT 'Periodo_Vacaciones', 'D', matricula, NULL,
           'Vacaciones quitadas: ' + CONVERT(VARCHAR(10), fecha_inicio_vac, 120)
           + ' a ' + CONVERT(VARCHAR(10), fecha_fin_vac, 120)
    FROM deleted;
END;
GO

-- 2.4) Especialidades del medico y si habilitan guardia (hace_guardia)
CREATE TRIGGER trg_aud_se_especializa
ON Se_Especializa
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Alta
    INSERT INTO Log_Auditoria_Guardias
        (tabla_afectada, operacion, matricula, id_turno, detalle)
    SELECT 'Se_Especializa', 'I', i.matricula, NULL,
           'Especialidad ' + CAST(i.id_especialidad AS VARCHAR(10))
           + ' agregada, hace_guardia = ' + ISNULL(CAST(i.hace_guardia AS VARCHAR(5)), 'NULL')
    FROM inserted i
    WHERE NOT EXISTS (SELECT 1 FROM deleted d
                      WHERE d.matricula = i.matricula
                        AND d.id_especialidad = i.id_especialidad);

    -- Baja
    INSERT INTO Log_Auditoria_Guardias
        (tabla_afectada, operacion, matricula, id_turno, detalle)
    SELECT 'Se_Especializa', 'D', d.matricula, NULL,
           'Especialidad ' + CAST(d.id_especialidad AS VARCHAR(10)) + ' quitada'
    FROM deleted d
    WHERE NOT EXISTS (SELECT 1 FROM inserted i
                      WHERE i.matricula = d.matricula
                        AND i.id_especialidad = d.id_especialidad);

    -- Modificacion de hace_guardia
    INSERT INTO Log_Auditoria_Guardias
        (tabla_afectada, operacion, matricula, id_turno, detalle)
    SELECT 'Se_Especializa', 'U', i.matricula, NULL,
           'Especialidad ' + CAST(i.id_especialidad AS VARCHAR(10))
           + ', hace_guardia: ' + ISNULL(CAST(d.hace_guardia AS VARCHAR(5)), 'NULL')
           + ' -> ' + ISNULL(CAST(i.hace_guardia AS VARCHAR(5)), 'NULL')
    FROM inserted i
    JOIN deleted d
         ON d.matricula = i.matricula
        AND d.id_especialidad = i.id_especialidad
    WHERE ISNULL(CAST(i.hace_guardia AS INT), -1) <> ISNULL(CAST(d.hace_guardia AS INT), -1);
END;
GO