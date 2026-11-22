CREATE OR ALTER VIEW dbo.VistaPacientes
AS  
SELECT
    Pe.tipo_doc,
    Pe.nro_doc,
    Pe.apellido,
    Pe.nombre_persona,
    Pa.fecha_nacimiento,
    Pa.sexo,
    Pe.activo
FROM dbo.PACIENTE AS Pa
JOIN dbo.PERSONA AS Pe
    ON pe.tipo_doc = pa.tipo_doc
   AND pe.nro_doc = pa.nro_doc;
GO

CREATE OR ALTER VIEW dbo.VistaDetalleInternacionesPaciente
AS
SELECT
    i.id_int,
    i.tipo_doc,
    i.nro_doc,
    pe.apellido,
    pe.nombre_persona,
    pa.fecha_nacimiento,
    pa.sexo,
    i.fecha_inicio_int,
    i.fecha_fin_int,
    i.matricula AS matricula_medico_principal,
    pm.apellido AS apellido_medico_principal,
    pm.nombre_persona AS nombre_medico_principal
FROM dbo.INTERNACION AS i
JOIN dbo.PACIENTE AS pa
    ON pa.tipo_doc = i.tipo_doc
   AND pa.nro_doc = i.nro_doc
JOIN dbo.PERSONA AS pe
    ON pe.tipo_doc = pa.tipo_doc
   AND pe.nro_doc = pa.nro_doc
LEFT JOIN dbo.MEDICO AS m
    ON m.matricula = i.matricula
LEFT JOIN dbo.PERSONA AS pm
    ON pm.tipo_doc = m.tipo_doc
   AND pm.nro_doc = m.nro_doc;
GO

