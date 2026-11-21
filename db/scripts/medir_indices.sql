-- ============================================================================
-- Script de medición de rendimiento: ANTES y DESPUÉS de db/scripts/indices.sql
-- Base de datos: Hospital (Microsoft SQL Server)
--
-- Modo de uso recomendado (dos pasadas comparables):
--   1. Pasada ANTES:
--      - Ejecutar este script sobre la base Hospital SIN los índices de
--        db/scripts/indices.sql (solo PKs clustered).
--      - En SSMS: activar "Include Actual Execution Plan" (Ctrl + M) antes de
--        ejecutar, o descomentar SET STATISTICS PROFILE ON / SET STATISTICS XML ON
--        más abajo para capturar el plan en sqlcmd / texto.
--      - Registrar para cada caso: logical reads (STATISTICS IO), CPU/elapsed
--        (STATISTICS TIME) y operadores del plan (Scan vs Seek, Key Lookup).
--   2. Aplicar índices:
--      - Ejecutar db/scripts/indices.sql.
--      - Opcional: actualizar estadísticas para el optimizador:
--          UPDATE STATISTICS dbo.CAMA;
--          UPDATE STATISTICS dbo.HABITACION;
--          UPDATE STATISTICS dbo.MEDICO;
--          UPDATE STATISTICS dbo.INTERNACION;
--   3. Pasada DESPUÉS:
--      - Ejecutar nuevamente este mismo script con las mismas opciones y
--        comparar logical reads, tiempos y planes de ejecución.
--
-- Notas:
--   - Este script es de SOLO LECTURA: no modifica datos, esquema, SPs ni triggers.
--   - Con datasets muy pequeños (p. ej. db/seed/poblar_hospital.sql tiene ~18
--     camas, 18 médicos y 15 internaciones, ~1 página de 8 KB por tabla), el
--     optimizador de SQL Server puede preferir un Clustered Index Scan por costo
--     mínimo. Para observar diferencias significativas en logical reads y Seeks,
--     conviene ejecutar la medición sobre un volumen de prueba ampliado.
--   - En una instancia local dedicada de pruebas, si se desea limpiar caché
--     entre pasadas, descomentar manualmente:
--       -- CHECKPOINT;
--       -- DBCC DROPCLEANBUFFERS;
--       -- DBCC FREEPROCCACHE;
-- ============================================================================

USE [Hospital];
GO

-- Opciones SET necesarias para que SQL Server pueda considerar índices filtrados
-- (p. ej. IX_CAMA_Libre) tanto en SSMS como en sqlcmd.
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- ----------------------------------------------------------------------------
-- 0. Diagnóstico del contexto de medición (estado de índices y volumen actual)
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- Selección dinámica de parámetros reales presentes en la base (sin modificar
-- datos y antes de activar STATISTICS IO/TIME para no ensuciar las métricas).
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- Activación de métricas de rendimiento y planes de ejecución
-- ----------------------------------------------------------------------------
-- En SSMS: activar "Include Actual Execution Plan" (Ctrl + M).
-- En sqlcmd o si se desea el plan real en salida tabular/XML, descomentar una:
-- SET STATISTICS PROFILE ON;
-- SET STATISTICS XML ON;

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- ============================================================================
-- CASO 1 (Q-01): Cantidad de camas libres por sector
-- Fuente: db/area_de_internaciones.sql y app/lib/server/hospital-sql.ts
-- Índices evaluados: IX_CAMA_Libre, IX_HABITACION_id_sector
-- ============================================================================
PRINT '=== CASO 1: Q-01 Cantidad de camas libres por sector ===';

SELECT
    S.id_sector   AS idSector,
    S.nombre_sector AS nombreSector,
    COUNT(*)      AS cantidadCamasLibres
FROM dbo.CAMA AS C
INNER JOIN dbo.HABITACION AS H
    ON C.nro_habitacion = H.nro_habitacion
INNER JOIN dbo.SECTOR AS S
    ON H.id_sector = S.id_sector
WHERE C.estado_cama = 'Libre'
GROUP BY S.id_sector, S.nombre_sector
ORDER BY S.id_sector
OPTION (RECOMPILE);

-- ============================================================================
-- CASO 2A (Q-02 - SP actual): dbo.detalle_camas_disponibles
-- Fuente: db/area_de_internaciones.sql (consumido por app/lib/server/hospital-sql.ts)
-- Índices evaluados: IX_CAMA_Libre, IX_HABITACION_id_sector
-- ============================================================================
IF OBJECT_ID(N'dbo.detalle_camas_disponibles', N'P') IS NOT NULL
BEGIN
    PRINT '=== CASO 2A: Q-02 EXEC dbo.detalle_camas_disponibles ===';
    EXEC dbo.detalle_camas_disponibles WITH RECOMPILE;
END
ELSE
BEGIN
    PRINT '=== CASO 2A: OMITIDO (dbo.detalle_camas_disponibles no está creado aún) ===';
END;

-- ============================================================================
-- CASO 2B (Q-02 - Filtrado por sector en SQL): CAMAS_LIBRES_DEL_SECTOR
-- Fuente: constante CAMAS_LIBRES_DEL_SECTOR en app/lib/server/hospital-sql.ts
-- Índices evaluados: IX_HABITACION_id_sector (covering) + IX_CAMA_Libre (covering)
-- Nota: OPTION (RECOMPILE) simula una consulta parametrizada sin plan cacheado
--       de la pasada anterior.
-- ============================================================================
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

-- ============================================================================
-- CASO 3 (trg_persona_baja): Validación de internación activa para un médico
-- Fuente: db/scripts/CREATE DATABASE Hospital;.sql (líneas 258-265)
-- Índices evaluados: IX_MEDICO_documento + IX_INTERNACION_matricula
-- ============================================================================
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

-- ============================================================================
-- CASO 4 (trg_persona_baja): Validación de internación activa para un paciente
-- Fuente: db/scripts/CREATE DATABASE Hospital;.sql (líneas 267-272)
-- Índice evaluado: IX_INTERNACION_paciente
-- ============================================================================
PRINT '=== CASO 4: trg_persona_baja - Paciente con internación activa ===';

SELECT
    intn.id_int
FROM dbo.INTERNACION AS intn
WHERE intn.tipo_doc = @tipo_doc_paciente
  AND intn.nro_doc = @nro_doc_paciente
  AND intn.fecha_fin_int IS NULL
OPTION (RECOMPILE);

-- ============================================================================
-- CASO 5A (trg_persona_baja): Proyección a HISTORIAL_INTERNACION por paciente
-- Fuente: db/scripts/CREATE DATABASE Hospital;.sql (líneas 317-333)
-- Índice evaluado: IX_INTERNACION_paciente (covering: sin Key Lookup)
-- ============================================================================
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

-- ============================================================================
-- CASO 5B (trg_persona_baja): Proyección a HISTORIAL_INTERNACION por médico
-- Fuente: db/scripts/CREATE DATABASE Hospital;.sql (líneas 317-340)
-- Índices evaluados: IX_MEDICO_documento + IX_INTERNACION_matricula (covering)
-- ============================================================================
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

-- Desactivar métricas al finalizar.
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
-- SET STATISTICS PROFILE OFF;
-- SET STATISTICS XML OFF;
GO
