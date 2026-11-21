-- ============================================================================
-- Ticket: Optimización de índices (Microsoft SQL Server)
-- Base de datos: Hospital (esquema vigente en db/scripts/CREATE DATABASE Hospital;.sql)
--
-- Alcance:
--   Crea los 5 índices NONCLUSTERED de prioridad alta identificados sobre las
--   consultas, stored procedures y triggers implementados en el repositorio.
--
-- Garantías:
--   - Idempotente: verifica sys.indexes antes de crear cada índice.
--   - No modifica claves primarias (PK CLUSTERED), tablas, triggers ni SPs.
--   - No duplica índices existentes.
--   - Configura las opciones SET requeridas por SQL Server para índices filtrados.
-- ============================================================================

USE [Hospital];
GO

-- Opciones requeridas por SQL Server para crear y utilizar índices filtrados.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- Validación previa de existencia de tablas objetivo en dbo.
IF OBJECT_ID(N'dbo.CAMA', N'U') IS NULL
    THROW 52001, N'No existe la tabla dbo.CAMA en la base Hospital.', 1;
IF OBJECT_ID(N'dbo.HABITACION', N'U') IS NULL
    THROW 52002, N'No existe la tabla dbo.HABITACION en la base Hospital.', 1;
IF OBJECT_ID(N'dbo.MEDICO', N'U') IS NULL
    THROW 52003, N'No existe la tabla dbo.MEDICO en la base Hospital.', 1;
IF OBJECT_ID(N'dbo.INTERNACION', N'U') IS NULL
    THROW 52004, N'No existe la tabla dbo.INTERNACION en la base Hospital.', 1;
GO

-- ----------------------------------------------------------------------------
-- 1. dbo.CAMA -> IX_CAMA_Libre (NONCLUSTERED FILTRADO + INCLUDE)
--    Consultas beneficiadas:
--      - Q-01: Cantidad de camas libres por sector
--              (db/area_de_internaciones.sql y app/lib/server/hospital-sql.ts)
--      - Q-02: Detalle de camas disponibles
--              (dbo.detalle_camas_disponibles y CAMAS_LIBRES_DEL_SECTOR)
--    Justificación:
--      CAMA.estado_cama solo admite 'Libre' u 'Ocupada' (baja cardinalidad) y
--      ambas consultas filtran por el literal estado_cama = 'Libre'. El índice
--      filtrado almacena únicamente las camas libres ordenadas por
--      (nro_habitacion, nro_cama) e incluye estado_cama para cubrir
--      dbo.detalle_camas_disponibles sin Key Lookups ni escaneo de camas ocupadas.
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 2. dbo.HABITACION -> IX_HABITACION_id_sector (NONCLUSTERED + INCLUDE)
--    Consultas beneficiadas:
--      - Q-01: Cantidad de camas libres por sector (JOIN SECTOR <-> HABITACION)
--      - Q-02: Detalle de camas libres por sector (filtro por id_sector y
--              ordenamiento por nro_habitacion)
--      - Integridad referencial: FK HABITACION.id_sector -> SECTOR.id_sector
--    Justificación:
--      SQL Server no crea índices automáticamente sobre claves foráneas.
--      Indexar (id_sector, nro_habitacion) con INCLUDE (piso, orientacion)
--      convierte el acceso en un Index Seek covering (0 Key Lookups) y provee
--      las filas ya ordenadas por nro_habitacion para Q-02.
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 3. dbo.MEDICO -> IX_MEDICO_documento (NONCLUSTERED)
--    Consultas beneficiadas:
--      - Trigger trg_persona_baja (db/scripts/CREATE DATABASE Hospital;.sql):
--        busca en MEDICO por (tipo_doc, nro_doc) en la validación de
--        internación activa, en HISTORIAL_MEDICO y en HISTORIAL_INTERNACION.
--      - Integridad referencial: FK MEDICO(tipo_doc, nro_doc) -> PERSONA
--        (acelera ON UPDATE CASCADE).
--    Justificación:
--      Elimina 3 Clustered Index Scans sobre MEDICO, tabla particularmente
--      costosa en I/O porque contiene foto VARBINARY(MAX). La PK clustered
--      (matricula) queda incluida implícitamente en el nivel hoja en SQL Server,
--      cubriendo por completo los joins por matricula sin Key Lookup.
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 4. dbo.INTERNACION -> IX_INTERNACION_paciente (NONCLUSTERED + INCLUDE)
--    Consultas beneficiadas:
--      - Trigger trg_persona_baja: validación de internación activa del
--        paciente (tipo_doc, nro_doc, fecha_fin_int IS NULL) y copiado de
--        todas sus internaciones a HISTORIAL_INTERNACION.
--      - Integridad referencial: FK INTERNACION(tipo_doc, nro_doc) -> PACIENTE.
--    Justificación:
--      Un único índice compuesto (tipo_doc, nro_doc, fecha_fin_int) con
--      INCLUDE (fecha_inicio_int, matricula) cubre ambos accesos: Seek exacto
--      sobre las 3 columnas para internaciones activas y Seek por prefijo
--      (tipo_doc, nro_doc) 100% covering (id_int está implícito por ser PK
--      clustered) para el archivado histórico.
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 5. dbo.INTERNACION -> IX_INTERNACION_matricula (NONCLUSTERED + INCLUDE)
--    Consultas beneficiadas:
--      - Trigger trg_persona_baja: validación de internación activa a cargo
--        del médico (matricula, fecha_fin_int IS NULL) y archivado de sus
--        internaciones en HISTORIAL_INTERNACION.
--      - Integridad referencial: FK INTERNACION.matricula -> MEDICO.matricula.
--    Justificación:
--      Elimina el Clustered Index Scan sobre INTERNACION al dar de baja un
--      médico y cubre todas las columnas proyectadas hacia HISTORIAL_INTERNACION
--      sin Key Lookups. Se mantiene sin filtro IS NOT NULL para garantizar su
--      uso en los JOIN actuales del trigger sin modificar el trigger.
-- ----------------------------------------------------------------------------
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

-- Verificación final de los índices creados.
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
