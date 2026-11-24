USE Hospital;
GO

CREATE OR ALTER VIEW dbo.vw_medicos
AS
SELECT
    m.matricula,
    m.tipo_doc,
    m.nro_doc,
    p.apellido,
    p.nombre_persona,
    p.activo,
    m.cuil_cuit,
    m.fecha_de_ingreso,
    m.max_guardias,
    m.foto
FROM dbo.MEDICO AS m
INNER JOIN dbo.PERSONA AS p
    ON m.tipo_doc = p.tipo_doc AND m.nro_doc = p.nro_doc;
GO