-- =====================================================================
-- Consulta: comentarios de las visitas medicas de un paciente
--           en una internacion determinada.
-- Usa la vista vw_comentarios_visitas_medicas (ejecutarla antes).
--
-- El backend debe enviar
--   @id_int              -> identifica la internacion
-- Y TAL VEZ TAMBIÉN
--   @tipo_doc, @nro_doc  -> identifican al paciente
-- =====================================================================

USE Hospital;
GO

-- ---------------------------------------------------------------------
-- SOLO PARA PROBAR EN SSMS / Visual Studio.
-- Cuando el backend ejecuta la consulta, estos DECLARE no se usan:
-- el backend pasa los valores como parametros.
-- Ajustar los tipos de dato a los de las columnas de las tablas.
-- ---------------------------------------------------------------------
-- DECLARE @tipo_doc VARCHAR(10) = 'DNI';
-- DECLARE @nro_doc  INT         = 12345678;
DECLARE @id_int   INT         = 1;

-- ---------------------------------------------------------------------
-- CONSULTA (la lista de columnas del SELECT decide que se muestra)
-- ---------------------------------------------------------------------
SELECT
    comentario
    -- ...y lo demás que se quiera mostrar:
    -- , fecha_recorrido
    -- , hora_recorrido
    -- , apellido_medico
    -- , nombre_medico
FROM vw_comentarios_visitas_medicas
WHERE id_int = @id_int
    -- AND tipo_doc = @tipo_doc
    -- AND nro_doc  = @nro_doc 
ORDER BY fecha_recorrido, hora_recorrido;
GO