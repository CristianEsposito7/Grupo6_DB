IF NOT EXISTS (
    SELECT 1
    FROM dbo.USUARIO
    WHERE username = N'admin'
)
BEGIN
    INSERT INTO dbo.USUARIO (
        username,
        password_hash,
        rol,
        tipo_doc,
        nro_doc
    )
    VALUES (
        N'admin',
        '$2b$12$k31.a.Idy7QoMbIXcVSuI.Ud.PWlrtXWMIMCQo43EpM2ZwEQvFz8.',
        'admin',
        NULL,
        NULL
    );
END;
GO