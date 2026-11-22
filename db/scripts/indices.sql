-- Creación idempotente de índices NONCLUSTERED sobre Hospital (SQL Server).

USE [Hospital];
GO

-- Opciones requeridas por SQL Server para índices filtrados.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

IF OBJECT_ID(N'dbo.CAMA', N'U') IS NULL
    THROW 52001, N'No existe la tabla dbo.CAMA en la base Hospital.', 1;
IF OBJECT_ID(N'dbo.HABITACION', N'U') IS NULL
    THROW 52002, N'No existe la tabla dbo.HABITACION en la base Hospital.', 1;
IF OBJECT_ID(N'dbo.MEDICO', N'U') IS NULL
    THROW 52003, N'No existe la tabla dbo.MEDICO en la base Hospital.', 1;
IF OBJECT_ID(N'dbo.INTERNACION', N'U') IS NULL
    THROW 52004, N'No existe la tabla dbo.INTERNACION en la base Hospital.', 1;
GO

-- 1. Camas libres por sector y detalle de disponibilidad (Q-01, Q-02).
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_CAMA_Libre'
      AND object_id = OBJECT_ID(N'dbo.CAMA')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_CAMA_Libre
        ON dbo.CAMA (nro_habitacion, nro_cama)
        INCLUDE (estado_cama)
        WHERE estado_cama = 'Libre';
END;
GO

-- 2. Join SECTOR-HABITACION, filtro por sector (Q-01, Q-02) y FK id_sector.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_HABITACION_id_sector'
      AND object_id = OBJECT_ID(N'dbo.HABITACION')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_HABITACION_id_sector
        ON dbo.HABITACION (id_sector, nro_habitacion)
        INCLUDE (piso, orientacion);
END;
GO

-- 3. Búsqueda de médico por documento en trg_persona_baja y FK a PERSONA.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_MEDICO_documento'
      AND object_id = OBJECT_ID(N'dbo.MEDICO')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_MEDICO_documento
        ON dbo.MEDICO (tipo_doc, nro_doc);
END;
GO

-- 4. Internaciones activas e historial por paciente en trg_persona_baja y FK a PACIENTE.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_INTERNACION_paciente'
      AND object_id = OBJECT_ID(N'dbo.INTERNACION')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_INTERNACION_paciente
        ON dbo.INTERNACION (tipo_doc, nro_doc, fecha_fin_int)
        INCLUDE (fecha_inicio_int, matricula);
END;
GO

-- 5. Internaciones activas e historial por médico en trg_persona_baja y FK a MEDICO.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_INTERNACION_matricula'
      AND object_id = OBJECT_ID(N'dbo.INTERNACION')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_INTERNACION_matricula
        ON dbo.INTERNACION (matricula, fecha_fin_int)
        INCLUDE (fecha_inicio_int, tipo_doc, nro_doc);
END;
GO

-- Verificación de índices creados.
SELECT
    OBJECT_NAME(i.object_id) AS tabla,
    i.name                   AS indice,
    i.type_desc              AS tipo,
    i.is_unique              AS es_unico,
    i.has_filter             AS es_filtrado,
    i.filter_definition      AS filtro
FROM sys.indexes AS i
WHERE i.object_id IN (
    OBJECT_ID(N'dbo.CAMA'),
    OBJECT_ID(N'dbo.HABITACION'),
    OBJECT_ID(N'dbo.MEDICO'),
    OBJECT_ID(N'dbo.INTERNACION')
)
  AND i.name IN (
    N'IX_CAMA_Libre',
    N'IX_HABITACION_id_sector',
    N'IX_MEDICO_documento',
    N'IX_INTERNACION_paciente',
    N'IX_INTERNACION_matricula'
)
ORDER BY tabla, indice;
GO
