-- =====================================================================
-- Consulta: auditoria de cambios que afectan la asignacion de guardias.
-- Usa la vista vw_auditoria_guardias (ejecutarla antes).
--
-- El backend puede enviar:
--   @fecha_desde, @fecha_hasta -> rango de fechas (obligatorios)
--   @usuario                   -> opcional; NULL = todos los usuarios
--   @matricula                 -> opcional; NULL = todos los medicos
-- =====================================================================

USE Hospital;
GO

-- ---------------------------------------------------------------------
-- SOLO PARA PROBAR EN SSMS / Visual Studio.
-- Cuando el backend ejecuta la consulta, estos DECLARE no se usan:
-- el backend pasa los valores como parametros.
-- ---------------------------------------------------------------------
DECLARE @fecha_desde DATE         = '2026-11-01';
DECLARE @fecha_hasta DATE         = '2026-11-30';
DECLARE @usuario     VARCHAR(128) = NULL;
DECLARE @matricula   INT          = NULL;
-- ---------------------------------------------------------------------
-- CONSULTA (la lista de columnas del SELECT decide que se muestra)
-- ---------------------------------------------------------------------
SELECT
    usuario,
    fecha_hora,
    tabla_afectada,
    operacion,
    matricula,
    id_turno,
    detalle
    -- ...y lo demas que se quiera mostrar:
    -- , apellido_medico
    -- , nombre_medico
    -- , fecha_turno
    -- , hora_inicio_turno
    -- , hora_fin_turno
FROM vw_auditoria_guardias
WHERE fecha_hora >= @fecha_desde
    AND fecha_hora <  DATEADD(DAY, 1, @fecha_hasta)
    AND (@usuario   IS NULL OR usuario   = @usuario)
    AND (@matricula IS NULL OR matricula = @matricula)
ORDER BY fecha_hora DESC;
GO