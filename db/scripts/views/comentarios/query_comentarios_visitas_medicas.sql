-- Ejemplo manual. En la aplicación id_int se vincula como parámetro tipado.
USE Hospital;
GO
DECLARE @id_int INT = 1;
SELECT
    id_coment, comentario, id_recorrido, fecha_recorrido, hora_recorrido,
    matricula, apellido_medico, nombre_medico
FROM dbo.vw_comentarios_visitas_medicas
WHERE id_int = @id_int
ORDER BY fecha_recorrido DESC, hora_recorrido DESC, id_coment DESC;
GO
