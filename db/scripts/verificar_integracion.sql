USE Hospital;
GO
SET NOCOUNT ON;
IF COL_LENGTH('dbo.PERSONA', 'activo') IS NULL
    THROW 54002, 'Falta PERSONA.activo.', 1;
IF OBJECT_ID('dbo.USUARIO','U') IS NULL OR OBJECT_ID('dbo.AUDITORIA_GUARDIAS','U') IS NULL
    THROW 54006, 'Faltan usuarios o la tabla canónica de auditoría.', 1;
IF OBJECT_ID('dbo.vw_guardias','V') IS NULL
   OR OBJECT_ID('dbo.vw_medicos','V') IS NULL
   OR OBJECT_ID('dbo.vw_comentarios_visitas_medicas','V') IS NULL
   OR OBJECT_ID('dbo.vw_auditoria_guardias','V') IS NULL
    THROW 54007, 'Faltan las vistas de médicos, guardias, comentarios o auditoría.', 1;
IF (SELECT COUNT(*) FROM sys.triggers WHERE name IN
    ('trg_aud_proteger','trg_aud_medico','trg_aud_se_especializa','trg_aud_vacaciones','trg_aud_turno','trg_aud_hace_guardia')
    AND is_disabled=0) <> 6
    THROW 54008, 'Faltan triggers activos de auditoría.', 1;
IF OBJECT_ID('dbo.VistaPacientes','V') IS NULL
   OR OBJECT_ID('dbo.VistaDetalleInternacionesPaciente','V') IS NULL
   OR OBJECT_ID('dbo.PacienteParticular','IF') IS NULL
    THROW 54003, 'Faltan vistas o la función de paciente.', 1;
IF OBJECT_ID('dbo.GenerarGuardiasMensuales','P') IS NULL
   OR OBJECT_ID('dbo.IngresarPaciente','P') IS NULL
   OR OBJECT_ID('dbo.TrasladarPaciente','P') IS NULL
   OR OBJECT_ID('dbo.EgresarPaciente','P') IS NULL
   OR OBJECT_ID('dbo.detalle_camas_disponibles','P') IS NULL
    THROW 54004, 'Faltan procedimientos de la aplicación.', 1;
IF (SELECT COUNT(*) FROM sys.indexes WHERE
      (object_id = OBJECT_ID('dbo.CAMA') AND name = 'IX_CAMA_Libre' AND has_filter = 1)
   OR (object_id = OBJECT_ID('dbo.HABITACION') AND name = 'IX_HABITACION_id_sector')
   OR (object_id = OBJECT_ID('dbo.MEDICO') AND name = 'IX_MEDICO_documento')
   OR (object_id = OBJECT_ID('dbo.INTERNACION') AND name IN ('IX_INTERNACION_paciente','IX_INTERNACION_matricula'))) <> 5
    THROW 54005, 'Faltan índices de la integración.', 1;
SELECT 'Objetos e índices de la integración presentes' AS resultado;
GO
