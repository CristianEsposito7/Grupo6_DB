-- Consulta manual de dbo.vw_auditoria_guardias.
-- usuario contiene el username web cuando el cambio viene de la aplicación.
-- Sin usuario_web (por ejemplo, SSMS), contiene el login de SQL Server.
USE Hospital;
GO
DECLARE @fecha_desde DATE = '2026-11-01';
DECLARE @fecha_hasta DATE = '2026-11-30';
DECLARE @usuario NVARCHAR(128) = NULL;
DECLARE @matricula SMALLINT = NULL;

IF @fecha_hasta < @fecha_desde OR @fecha_hasta = '9999-12-31'
    THROW 54700, 'Rango de fechas inválido para la consulta de auditoría.', 1;

SELECT
    id_auditoria, usuario, equipo, fecha_hora,
    tabla_afectada, operacion, clave,
    valores_anteriores, valores_nuevos,
    matricula, apellido_medico, nombre_medico,
    id_especialidad, nombre_especialidad, nro_vacacion,
    id_turno, fecha_turno, hora_inicio_turno, hora_fin_turno
FROM dbo.vw_auditoria_guardias
WHERE fecha_hora >= @fecha_desde
  AND fecha_hora < DATEADD(DAY, 1, @fecha_hasta)
  AND (@usuario IS NULL OR usuario = @usuario)
  AND (@matricula IS NULL OR matricula = @matricula)
ORDER BY fecha_hora DESC, id_auditoria DESC;
GO
