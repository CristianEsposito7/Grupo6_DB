-- Ejecutar después de db/scripts/auditoria_guardias.sql.
-- Una sola fuente de auditoría: AUDITORIA_GUARDIAS.
-- LEFT JOIN conserva eventos aunque el médico, especialidad o turno ya no exista.
USE Hospital;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER VIEW dbo.vw_auditoria_guardias
AS
SELECT
    a.id_auditoria, a.fecha_hora, a.usuario, a.equipo,
    a.tabla_afectada, a.operacion, a.clave,
    a.valores_anteriores, a.valores_nuevos,
    k.matricula, k.id_turno, k.id_especialidad, k.nro_vacacion,
    p.apellido AS apellido_medico, p.nombre_persona AS nombre_medico,
    e.nombre_especialidad,
    t.fecha_turno, t.hora_inicio_turno, t.hora_fin_turno
FROM dbo.AUDITORIA_GUARDIAS a
OUTER APPLY (
    -- Las claves son las etiquetas generadas por los triggers canónicos.
    -- TRY_CONVERT permite seguir mostrando eventos con claves no interpretables.
    SELECT
        MAX(CASE WHEN kv.campo = 'matricula' THEN kv.valor END) AS matricula,
        MAX(CASE WHEN kv.campo = 'id_turno' THEN kv.valor END) AS id_turno,
        MAX(CASE WHEN kv.campo = 'id_especialidad' THEN kv.valor END) AS id_especialidad,
        MAX(CASE WHEN kv.campo = 'nro_vacacion' THEN kv.valor END) AS nro_vacacion
    FROM STRING_SPLIT(a.clave, ';') s
    CROSS APPLY (
        SELECT LTRIM(RTRIM(s.value)) AS fragmento
    ) f
    CROSS APPLY (
        SELECT
            LEFT(f.fragmento, CHARINDEX('=', f.fragmento + '=') - 1) AS campo,
            TRY_CONVERT(INT, SUBSTRING(f.fragmento, CHARINDEX('=', f.fragmento + '=') + 1, 100)) AS valor
    ) kv
) k
LEFT JOIN dbo.MEDICO m ON m.matricula = k.matricula
LEFT JOIN dbo.PERSONA p ON p.tipo_doc = m.tipo_doc AND p.nro_doc = m.nro_doc
LEFT JOIN dbo.ESPECIALIDAD e ON e.id_especialidad = k.id_especialidad
LEFT JOIN dbo.TURNO t ON t.id_turno = k.id_turno;
GO
