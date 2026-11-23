-- COMENTARIO se relaciona con recorrido e internación mediante REGISTRA.
-- La fecha y el autor son los del recorrido, no los del médico principal.
USE Hospital;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER VIEW dbo.vw_comentarios_visitas_medicas
AS
SELECT
    pa.tipo_doc, pa.nro_doc,
    pp.apellido AS apellido_paciente, pp.nombre_persona AS nombre_paciente,
    i.id_int, i.fecha_inicio_int, i.fecha_fin_int,
    r.id_recorrido, r.fecha_recorrido, r.hora_recorrido,
    m.matricula, pm.apellido AS apellido_medico, pm.nombre_persona AS nombre_medico,
    c.id_coment, c.texto AS comentario
FROM dbo.REGISTRA rg
JOIN dbo.COMENTARIO c ON c.id_coment = rg.id_coment
JOIN dbo.RECORRIDO r ON r.id_recorrido = rg.id_recorrido
JOIN dbo.INTERNACION i ON i.id_int = rg.id_int
JOIN dbo.PACIENTE pa ON pa.tipo_doc = i.tipo_doc AND pa.nro_doc = i.nro_doc
JOIN dbo.PERSONA pp ON pp.tipo_doc = pa.tipo_doc AND pp.nro_doc = pa.nro_doc
JOIN dbo.MEDICO m ON m.matricula = r.matricula
JOIN dbo.PERSONA pm ON pm.tipo_doc = m.tipo_doc AND pm.nro_doc = m.nro_doc;
GO
