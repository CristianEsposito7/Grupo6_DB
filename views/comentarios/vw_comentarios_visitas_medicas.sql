-- =====================================================================
-- Vista: vw_comentarios_visitas_medicas
-- Requerimiento (area de seguimiento medico):
--   Listado de los comentarios de las visitas medicas a un paciente
--   en una cierta internacion.
--
-- La vista expone todo lo disponible (paciente, internacion, recorrido,
-- medico y comentario). El filtrado por paciente e internacion y la
-- eleccion de las columnas a mostrar se hacen en la consulta
-- (ver query_comentarios_visitas_medicas.sql).
--
-- Orden de ejecucion: 1) tablas  2) esta vista  3) la consulta
-- =====================================================================

USE Hospital;
GO

CREATE VIEW vw_comentarios_visitas_medicas
AS
SELECT
    -- Paciente
    pa.tipo_doc,
    pa.nro_doc,
    pp.Apellido            AS apellido_paciente,
    pp.Nombre_persona      AS nombre_paciente,
    -- Internacion
    i.id_int,
    i.fecha_inicio_int,
    i.fecha_fin_int,
    -- Visita (recorrido)
    r.id_recorrido,
    r.fecha_recorrido,
    r.hora_recorrido,
    -- Medico que realizó la visita
    m.matricula,
    pm.Apellido            AS apellido_medico,
    pm.Nombre_persona      AS nombre_medico,
    -- Comentario
    c.id_coment,
    c.texto                AS comentario
FROM Comentario c
JOIN Recorrido r
     ON r.id_recorrido = c.id_recorrido
JOIN Internacion i
     ON i.id_int = c.id_int
JOIN Paciente pa
     ON pa.tipo_doc = i.tipo_doc
    AND pa.nro_doc  = i.nro_doc
JOIN Persona pp
     ON pp.tipo_doc = pa.tipo_doc
    AND pp.nro_doc  = pa.nro_doc
JOIN Medico m
     ON m.matricula = r.matricula
JOIN Persona pm
     ON pm.tipo_doc = m.tipo_doc
    AND pm.nro_doc  = m.nro_doc;
GO