Use Hospital
-- =============================================================
-- SEED DE USUARIOS
-- =============================================================

-- MÉDICA: dra.perez
-- Buscar documento pendiente en MEDICO.

IF NOT EXISTS (
    SELECT 1 FROM dbo.USUARIO WHERE username = N'dra.perez'
)
BEGIN
    INSERT INTO dbo.USUARIO (
        username, password_hash, rol, tipo_doc, nro_doc, activo
    )
    SELECT
        N'dra.perez',
        '$2b$12$ZmbT.ZhF21XgX0PUIUqfduHPTS/YdKacPQBizYSjHOn6XzfUJhZNG',
        'medico',
        x.tipo_doc,
        x.nro_doc,
        1
    FROM dbo.MEDICO x
    WHERE x.tipo_doc = 'DNI'
      AND x.nro_doc = 90000005; -- REEMPLAZAR por documento real

    IF @@ROWCOUNT = 0
        PRINT N'ATENCIÓN: dra.perez no fue creada. Falta verificar su documento en MEDICO.';
END
ELSE
    PRINT N'dra.perez ya existe: se omite.';
GO


-- PACIENTE: paciente1

IF NOT EXISTS (
    SELECT 1 FROM dbo.USUARIO WHERE username = N'paciente1'
)
BEGIN
    INSERT INTO dbo.USUARIO (
        username, password_hash, rol, tipo_doc, nro_doc, activo
    )
    SELECT
        N'paciente1',
        '$2b$12$vLpU7WCjSP1aOCxO/8sIue3dbAnL5uRN7Eixg2yi3MjjeL06Kkj3O',
        'paciente',
        x.tipo_doc,
        x.nro_doc,
        1
    FROM dbo.PACIENTE x
    WHERE x.tipo_doc = 'DNI'
      AND x.nro_doc = 90000021;

    IF @@ROWCOUNT = 0
        PRINT N'ATENCIÓN: paciente1 no fue creado. No existe en PACIENTE.';
END
ELSE
    PRINT N'paciente1 ya existe: se omite.';
GO


-- EX EMPLEADO: ex.empleado
-- Buscar documento pendiente en MEDICO.

IF NOT EXISTS (
    SELECT 1 FROM dbo.USUARIO WHERE username = N'ex.empleado'
)
BEGIN
    INSERT INTO dbo.USUARIO (
        username, password_hash, rol, tipo_doc, nro_doc, activo
    )
    SELECT
        N'ex.empleado',
        '$2b$12$n79YVbJW9Wq6KoT.clStfeBXZ8RKsQJTqwpDhDq2IYowq0maEhy8e',
        'medico',
        x.tipo_doc,
        x.nro_doc,
        0
    FROM dbo.MEDICO x
    WHERE x.tipo_doc = 'DNI'
      AND x.nro_doc = 90000022;

    IF @@ROWCOUNT = 0
        PRINT N'ATENCIÓN: ex.empleado no fue creado. Falta verificar su documento en MEDICO.';
END
ELSE
    PRINT N'ex.empleado ya existe: se omite.';
GO


-- VERIFICACIÓN

SELECT
    id_usuario,
    username,
    rol,
    tipo_doc,
    nro_doc,
    activo
FROM dbo.USUARIO
ORDER BY id_usuario;
GO