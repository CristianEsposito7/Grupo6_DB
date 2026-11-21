-- Medición de rendimiento (solo lectura) ANTES y DESPUÉS de db/scripts/indices.sql.
-- Ejecutar una vez sin índices y otra tras correr indices.sql (con Ctrl+M en SSMS
-- o descomentando SET STATISTICS PROFILE ON para ver planes en texto).

USE [Hospital];
GO

-- Opciones SET requeridas para que SQL Server utilice índices filtrados.
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- Estado actual de los índices y tamaño de las tablas objetivo.
PRINT '=== 0. CONTEXTO: ÍNDICES PRESENTES EN ESTA PASADA ===';

SELECT
    v.tabla,
    v.indice,
    CASE WHEN i.index_id IS NOT NULL THEN N'PRESENTE (DESPUÉS)' ELSE N'AUSENTE (ANTES)' END AS estado,
    i.type_desc         AS tipo,
    i.filter_definition AS filtro
FROM (VALUES
    (N'CAMA',        N'IX_CAMA_Libre'),
    (N'HABITACION',  N'IX_HABITACION_id_sector'),
    (N'MEDICO',      N'IX_MEDICO_documento'),
    (N'INTERNACION', N'IX_INTERNACION_paciente'),
    (N'INTERNACION', N'IX_INTERNACION_matricula')
) AS v(tabla, indice)
LEFT JOIN sys.indexes AS i
    ON i.object_id = OBJECT_ID(N'dbo.' + v.tabla)
   AND i.name = v.indice
ORDER BY v.tabla, v.indice;

PRINT '=== 0. CONTEXTO: FILAS Y PÁGINAS DE LAS TABLAS OBJETIVO ===';

SELECT
    OBJECT_NAME(ps.object_id) AS tabla,
    i.name                    AS indice_clustered,
    SUM(ps.row_count)         AS filas,
    SUM(ps.used_page_count)   AS paginas_usadas
FROM sys.dm_db_partition_stats AS ps
INNER JOIN sys.indexes AS i
    ON i.object_id = ps.object_id
   AND i.index_id = ps.index_id
WHERE ps.object_id IN (
    OBJECT_ID(N'dbo.CAMA'),
    OBJECT_ID(N'dbo.HABITACION'),
    OBJECT_ID(N'dbo.MEDICO'),
    OBJECT_ID(N'dbo.INTERNACION')
)
  AND ps.index_id IN (0, 1)
GROUP BY ps.object_id, i.name
ORDER BY tabla;
GO

-- Parámetros reales de la base (cargados antes de activar STATISTICS IO/TIME).
DECLARE @id_sector         TINYINT;
DECLARE @tipo_doc_medico   VARCHAR(10);
DECLARE @nro_doc_medico    INT;
DECLARE @tipo_doc_paciente VARCHAR(10);
DECLARE @nro_doc_paciente  INT;

SELECT TOP (1)
    @id_sector = h.id_sector
FROM dbo.HABITACION AS h
INNER JOIN dbo.CAMA AS c
    ON c.nro_habitacion = h.nro_habitacion
WHERE c.estado_cama = 'Libre'
ORDER BY h.id_sector;

IF @id_sector IS NULL
    SELECT TOP (1) @id_sector = id_sector FROM dbo.SECTOR ORDER BY id_sector;

SELECT TOP (1)
    @tipo_doc_medico = m.tipo_doc,
    @nro_doc_medico  = m.nro_doc
FROM dbo.MEDICO AS m
INNER JOIN dbo.INTERNACION AS intn
    ON intn.matricula = m.matricula
ORDER BY CASE WHEN intn.fecha_fin_int IS NULL THEN 0 ELSE 1 END, m.matricula;

IF @nro_doc_medico IS NULL
    SELECT TOP (1) @tipo_doc_medico = tipo_doc, @nro_doc_medico = nro_doc
    FROM dbo.MEDICO
    ORDER BY matricula;

SELECT TOP (1)
    @tipo_doc_paciente = intn.tipo_doc,
    @nro_doc_paciente  = intn.nro_doc
FROM dbo.INTERNACION AS intn
WHERE intn.nro_doc IS NOT NULL
ORDER BY CASE WHEN intn.fecha_fin_int IS NULL THEN 0 ELSE 1 END, intn.id_int;

PRINT CONCAT(
    'Parámetros de prueba -> id_sector=', ISNULL(CAST(@id_sector AS VARCHAR(10)), 'NULL'),
    ', medico=', ISNULL(@tipo_doc_medico, 'NULL'), ':', ISNULL(CAST(@nro_doc_medico AS VARCHAR(15)), 'NULL'),
    ', paciente=', ISNULL(@tipo_doc_paciente, 'NULL'), ':', ISNULL(CAST(@nro_doc_paciente AS VARCHAR(15)), 'NULL')
);

-- Descomentar si no se usa "Include Actual Execution Plan" (Ctrl+M) en SSMS:
-- SET STATISTICS PROFILE ON;
-- SET STATISTICS XML ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Caso 1 (Q-01): camas libres por sector -> IX_CAMA_Libre, IX_HABITACION_id_sector.
PRINT '=== CASO 1: Q-01 Cantidad de camas libres por sector ===';

SELECT
    S.id_sector     AS idSector,
    S.nombre_sector AS nombreSector,
    COUNT(*)        AS cantidadCamasLibres
FROM dbo.CAMA AS C
INNER JOIN dbo.HABITACION AS H
    ON C.nro_habitacion = H.nro_habitacion
INNER JOIN dbo.SECTOR AS S
    ON H.id_sector = S.id_sector
WHERE C.estado_cama = 'Libre'
GROUP BY S.id_sector, S.nombre_sector
ORDER BY S.id_sector
OPTION (RECOMPILE);

-- Caso 2A (Q-02): SP actual -> IX_CAMA_Libre, IX_HABITACION_id_sector.
IF OBJECT_ID(N'dbo.detalle_camas_disponibles', N'P') IS NOT NULL
BEGIN
    PRINT '=== CASO 2A: Q-02 EXEC dbo.detalle_camas_disponibles ===';
    EXEC dbo.detalle_camas_disponibles WITH RECOMPILE;
END
ELSE
BEGIN
    PRINT '=== CASO 2A: OMITIDO (dbo.detalle_camas_disponibles no está creado aún) ===';
END;

-- Caso 2B (Q-02): camas libres filtradas por sector -> IX_HABITACION_id_sector, IX_CAMA_Libre.
PRINT '=== CASO 2B: Q-02 Detalle de camas libres filtrado por @id_sector ===';

SELECT
    h.nro_habitacion AS nroHabitacion,
    h.piso           AS piso,
    h.orientacion    AS orientacion,
    c.nro_cama       AS nroCama,
    c.estado_cama    AS estadoCama
FROM dbo.CAMA AS c
INNER JOIN dbo.HABITACION AS h
    ON h.nro_habitacion = c.nro_habitacion
WHERE h.id_sector = @id_sector
  AND c.estado_cama = 'Libre'
ORDER BY h.nro_habitacion, c.nro_cama
OPTION (RECOMPILE);

-- Caso 3 (trg_persona_baja): médico con internación activa -> IX_MEDICO_documento, IX_INTERNACION_matricula.
PRINT '=== CASO 3: trg_persona_baja - Médico con internación activa ===';

SELECT
    m.matricula,
    intn.id_int
FROM dbo.MEDICO AS m
INNER JOIN dbo.INTERNACION AS intn
    ON intn.matricula = m.matricula
WHERE m.tipo_doc = @tipo_doc_medico
  AND m.nro_doc = @nro_doc_medico
  AND intn.fecha_fin_int IS NULL
OPTION (RECOMPILE);

-- Caso 4 (trg_persona_baja): paciente con internación activa -> IX_INTERNACION_paciente.
PRINT '=== CASO 4: trg_persona_baja - Paciente con internación activa ===';

SELECT
    intn.id_int
FROM dbo.INTERNACION AS intn
WHERE intn.tipo_doc = @tipo_doc_paciente
  AND intn.nro_doc = @nro_doc_paciente
  AND intn.fecha_fin_int IS NULL
OPTION (RECOMPILE);

-- Caso 5A (trg_persona_baja): historial por paciente -> IX_INTERNACION_paciente.
PRINT '=== CASO 5A: trg_persona_baja - Historial de internaciones por paciente ===';

SELECT
    intn.id_int,
    intn.fecha_inicio_int,
    intn.fecha_fin_int,
    intn.tipo_doc,
    intn.nro_doc,
    intn.matricula
FROM dbo.INTERNACION AS intn
WHERE intn.tipo_doc = @tipo_doc_paciente
  AND intn.nro_doc = @nro_doc_paciente
OPTION (RECOMPILE);

-- Caso 5B (trg_persona_baja): historial por médico -> IX_MEDICO_documento, IX_INTERNACION_matricula.
PRINT '=== CASO 5B: trg_persona_baja - Historial de internaciones por médico ===';

SELECT
    intn.id_int,
    intn.fecha_inicio_int,
    intn.fecha_fin_int,
    intn.tipo_doc,
    intn.nro_doc,
    intn.matricula
FROM dbo.INTERNACION AS intn
INNER JOIN dbo.MEDICO AS m
    ON m.matricula = intn.matricula
WHERE m.tipo_doc = @tipo_doc_medico
  AND m.nro_doc = @nro_doc_medico
OPTION (RECOMPILE);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
-- SET STATISTICS PROFILE OFF;
-- SET STATISTICS XML OFF;
GO
