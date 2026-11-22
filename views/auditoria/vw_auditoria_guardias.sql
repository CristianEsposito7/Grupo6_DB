-- =====================================================================
-- Vista: vw_auditoria_guardias
-- Requerimiento (area de asignacion de guardias):
--   Auditoria sobre los usuarios que hacen cambios a datos que afectan
--   el proceso de asignacion de guardias.
--
-- La vista expone todo el log, enriquecido con el nombre del medico y
-- los datos del turno (guardia). El filtrado y la eleccion de columnas
-- se hacen en la consulta (ver query_auditoria_guardias.sql).
--
-- Se usan LEFT JOIN porque matricula e id_turno pueden ser NULL
-- (ej: cambio de vacaciones) o el turno/medico pudo haberse borrado
-- despues; en ese caso la fila del log se muestra igual.
--
-- Orden de ejecucion: 1) tablas  2) log_auditoria_guardias.sql
--                     3) esta vista  4) la consulta
-- =====================================================================

USE Hospital;
GO

CREATE VIEW vw_auditoria_guardias
AS
SELECT
    -- Quien y cuando
    l.id_log,
    l.fecha_hora_log,
    l.usuario,
    -- Que cambio
    l.tabla_afectada,
    l.operacion,
    l.detalle,
    -- Medico involucrado
    l.matricula,
    pm.Apellido            AS apellido_medico,
    pm.Nombre_persona      AS nombre_medico,
    -- Guardia (turno) cambiada
    l.id_turno,
    t.fecha_turno,
    t.hora_inicio_turno,
    t.hora_fin_turno
FROM Log_Auditoria_Guardias l
LEFT JOIN Medico m
    ON m.matricula = l.matricula
LEFT JOIN Persona pm
    ON pm.tipo_doc = m.tipo_doc
    AND pm.nro_doc  = m.nro_doc
LEFT JOIN Turno t
    ON t.id_turno = l.id_turno;
GO