USE Hospital;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER VIEW dbo.vw_guardias
AS
SELECT
    t.id_turno, t.fecha_turno, t.hora_inicio_turno, t.hora_fin_turno,
    hg.id_especialidad, e.nombre_especialidad,
    m.matricula, p.apellido AS apellido_medico, p.nombre_persona AS nombre_medico,
    m.max_guardias
FROM dbo.HACE_GUARDIA_EN hg
JOIN dbo.TURNO t ON t.id_turno = hg.id_turno
JOIN dbo.ESPECIALIDAD e ON e.id_especialidad = hg.id_especialidad
JOIN dbo.MEDICO m ON m.matricula = hg.matricula
JOIN dbo.PERSONA p ON p.tipo_doc = m.tipo_doc AND p.nro_doc = m.nro_doc;
GO
