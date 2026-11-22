USE Hospital;
GO

CREATE VIEW vw_guardias
AS
SELECT
    -- Turno (guardia)
    t.id_turno,
    t.fecha_turno,
    t.hora_inicio_turno,
    t.hora_fin_turno,
    -- Medico que la cubre
    m.matricula,
    p.Apellido              AS apellido_medico,
    p.Nombre_persona        AS nombre_medico,
    m.max_guardias
FROM Hace_Guardia_En hg
JOIN Turno t
    ON t.id_turno = hg.id_turno
JOIN Medico m
    ON m.matricula = hg.matricula
JOIN Persona p
    ON p.tipo_doc = m.tipo_doc
    AND p.nro_doc  = m.nro_doc;
GO