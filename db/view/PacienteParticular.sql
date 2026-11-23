CREATE OR ALTER FUNCTION dbo.PacienteParticular
(
    @tipo_doc VARCHAR(10),
    @nro_doc INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        pe.tipo_doc,
        pe.nro_doc,
        pe.apellido,
        pe.nombre_persona,
        pa.fecha_nacimiento,
        pa.sexo,
        pe.activo
    FROM dbo.PACIENTE AS pa
    INNER JOIN dbo.PERSONA AS pe
        ON pe.tipo_doc = pa.tipo_doc
       AND pe.nro_doc = pa.nro_doc
    WHERE pa.tipo_doc = @tipo_doc
      AND pa.nro_doc = @nro_doc
);
GO