
USE Hospital;
GO
-- Opciones requeridas por el índice filtrado en ambas familias de controladores.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

IF OBJECT_ID(N'dbo.USUARIO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.USUARIO (
        id_usuario     int           IDENTITY(1,1) NOT NULL,
        username       nvarchar(50)  NOT NULL,
        password_hash  varchar(255)  NOT NULL,   -- hash bcrypt
        rol            varchar(20)   NOT NULL,
        tipo_doc VARCHAR(10) NULL,
        nro_doc INT NULL CHECK (
            nro_doc IS NULL OR nro_doc BETWEEN 1000000 AND 99999999
        ),
        activo BIT NOT NULL
        CONSTRAINT DF_USUARIO_activo DEFAULT 1,
        CONSTRAINT PK_USUARIO          PRIMARY KEY (id_usuario),
        CONSTRAINT UQ_USUARIO_username UNIQUE (username),

        -- Para agregar un rol: modificar este CHECK y ROLES en lib/server/sesion.ts
        CONSTRAINT CK_USUARIO_rol CHECK (rol IN ('admin', 'medico', 'paciente')),

        -- Solo el admin puede no tener persona asociada. Los demás roles
        -- necesitan el documento completo. Además evita documentos a medias:
        -- con uno solo de los dos campos en NULL, la FK no se validaría.
        CONSTRAINT CK_USUARIO_documento CHECK (
               (rol = 'admin' AND tipo_doc IS NULL AND nro_doc IS NULL)
            OR (tipo_doc IS NOT NULL AND nro_doc IS NOT NULL)
        ),

        CONSTRAINT FK_USUARIO_PERSONA FOREIGN KEY (tipo_doc, nro_doc)
            REFERENCES dbo.PERSONA (tipo_doc, nro_doc)
    );

    -- Una cuenta por persona. Es un índice filtrado porque los admin sin
    -- persona tienen NULL y un índice único común los trataría como iguales.
    CREATE UNIQUE INDEX UX_USUARIO_persona
        ON dbo.USUARIO (tipo_doc, nro_doc)
        WHERE tipo_doc IS NOT NULL;
END;
GO
