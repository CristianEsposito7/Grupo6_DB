CREATE DATABASE Hospital;
GO

USE Hospital;
GO

-- 1. PERSONA
CREATE TABLE PERSONA (
    tipo_doc        VARCHAR(10) NOT NULL,
    nro_doc         INT   NOT NULL CHECK(nro_doc>=1000000 and nro_doc<=99999999), -- este esquemas es mejor que dni>=0 por que no permite dni=1
    apellido        VARCHAR(20) NOT NULL,
    nombre_persona  VARCHAR(20) NOT NULL,
    es_paciente     BIT         NOT NULL,
    activo          BIT         NOT NULL CONSTRAINT DF_PERSONA_activo DEFAULT (1),
    PRIMARY KEY (tipo_doc, nro_doc)
);

-- 2. PACIENTE
CREATE TABLE PACIENTE (
    tipo_doc          VARCHAR(10) NOT NULL,
    nro_doc           INT         CHECK(nro_doc>=0),
    fecha_nacimiento  DATE        NOT NULL,
    sexo              CHAR(1)  NOT NULL   CHECK(sexo='F' OR sexo='M'),
    PRIMARY KEY (tipo_doc, nro_doc),
    FOREIGN KEY (tipo_doc, nro_doc) REFERENCES PERSONA (tipo_doc, nro_doc) ON UPDATE CASCADE --ON DELETE CASCADE,
);

 
-- 3. MEDICO
CREATE TABLE MEDICO (
    matricula         SMALLINT       NOT NULL CHECK(matricula>=0),
    cuil_cuit         VARCHAR(13)    NOT NULL CHECK(cuil_cuit LIKE '[0-9][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]-[0-9]'),
    foto              VARBINARY(MAX) NOT NULL,
    max_guardias      TINYINT ,      --CHECK(max_guardias>=0) redundante tinyint va de [0,255]
    fecha_de_ingreso  DATE           NOT NULL,
    tipo_doc          VARCHAR(10)    NOT NULL,
    nro_doc           INT            NOT NULL CHECK(nro_doc>=0),
    PRIMARY KEY (matricula),
    FOREIGN KEY (tipo_doc, nro_doc) REFERENCES PERSONA (tipo_doc, nro_doc) ON UPDATE CASCADE --ON DELETE CASCADE,
);
 
-- 6. SECTOR
CREATE TABLE SECTOR (
    id_sector       TINYINT     IDENTITY(0,1),
    nombre_sector   VARCHAR(25) NOT NULL,
    PRIMARY KEY (id_sector)
);
 
-- 7. HABITACION
CREATE TABLE HABITACION (
    nro_habitacion  SMALLINT    NOT NULL    CHECK(nro_habitacion>=0),
    piso            TINYINT     NOT NULL,
    orientacion     CHAR(1)     NOT NULL    CHECK(orientacion='N' OR orientacion='S' OR orientacion='E' OR orientacion='O'),
    id_sector       TINYINT     NOT NULL,
    PRIMARY KEY (nro_habitacion),
    FOREIGN KEY (id_sector) REFERENCES SECTOR (id_sector) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 8. CAMA
CREATE TABLE CAMA (
    nro_habitacion  SMALLINT   NOT NULL,
    nro_cama        TINYINT    NOT NULL,
    estado_cama     VARCHAR(7) NOT NULL     CHECK(estado_cama='Libre' OR estado_cama='Ocupada'),
    PRIMARY KEY (nro_habitacion, nro_cama),
    FOREIGN KEY (nro_habitacion) REFERENCES HABITACION (nro_habitacion) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 4. INTERNACION (fecha_de_fin queda NULL mientras el paciente sigue internado)
CREATE TABLE INTERNACION (
    id_int              INT         NOT NULL   IDENTITY(0,1),
    fecha_inicio_int    DATE        NOT NULL,
    fecha_fin_int       DATE        NULL, 
    tipo_doc            VARCHAR(10) NOT NULL,
    nro_doc             INT         CHECK(nro_doc>=0),
    matricula           SMALLINT    CHECK(matricula>=0),   -- medico principal

    CONSTRAINT CK_internacion_Fechas CHECK(fecha_fin_int is NULL or fecha_fin_int>=fecha_inicio_int), --Logico
    PRIMARY KEY (id_int),
    FOREIGN KEY (tipo_doc, nro_doc) REFERENCES PACIENTE (tipo_doc, nro_doc) ON UPDATE CASCADE, --ON DELETE CASCADE,
    FOREIGN KEY (matricula) REFERENCES MEDICO (matricula) --ON UPDATE CASCADE<provisorio> --ON DELETE CASCADE 
);
 
-- 5. ASIGNADO_A
CREATE TABLE ASIGNADO_A (
    id_int              INT         NOT NULL,
    fecha_asignacion    DATE        NOT NULL,
    hora_asignacion     TIME(0)     NOT NULL,
    nro_habitacion      SMALLINT    NOT NULL,
    nro_cama            TINYINT     NOT NULL,
    PRIMARY KEY (id_int, fecha_asignacion, hora_asignacion),
    FOREIGN KEY (id_int) REFERENCES INTERNACION (id_int) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (nro_habitacion, nro_cama) REFERENCES CAMA (nro_habitacion, nro_cama) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 11. ESPECIALIDAD
CREATE TABLE ESPECIALIDAD (
    id_especialidad             TINYINT         IDENTITY(0,1),
    nombre_especialidad         VARCHAR(60)     NOT NULL,
    descripcion_especialidad    VARCHAR(140)    NOT NULL,
    PRIMARY KEY (id_especialidad)
);
 
-- 9. SE_ESPECIALIZA
CREATE TABLE SE_ESPECIALIZA (
    matricula        SMALLINT   NOT NULL,
    id_especialidad  TINYINT    NOT NULL,
    hace_guardia     BIT        NOT NULL,
    PRIMARY KEY (matricula, id_especialidad),
    FOREIGN KEY (matricula) REFERENCES MEDICO (matricula) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (id_especialidad) REFERENCES ESPECIALIDAD (id_especialidad) ON UPDATE CASCADE ON DELETE CASCADE
);
 
-- 10. PERIODO_DE_VACACIONES
CREATE TABLE PERIODO_DE_VACACIONES (
    nro_vacacion     INT        IDENTITY(0,1),
    matricula        SMALLINT   NOT NULL,
    fecha_inicio_vac DATE       NOT NULL,
    fecha_fin_vac    DATE       NOT NULL,
    CONSTRAINT fecha_vaciones
     CHECK(fecha_fin_vac>fecha_inicio_vac),
    PRIMARY KEY (matricula, nro_vacacion),
    FOREIGN KEY (matricula) REFERENCES MEDICO (matricula) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 13. TURNO
CREATE TABLE TURNO (
    id_turno            INT     IDENTITY(0,1),
    fecha_turno         DATE    NOT NULL,
    hora_inicio_turno   TIME(0) NOT NULL,
    hora_fin_turno      TIME(0) NOT NULL,
    CONSTRAINT horas_turno
     CHECK(hora_fin_turno>=hora_inicio_turno),
    PRIMARY KEY (id_turno)
);
 
-- 12. HACE_GUARDIA_EN
CREATE TABLE HACE_GUARDIA_EN (
    matricula        SMALLINT   CHECK(matricula>=0),
    id_especialidad  TINYINT    NOT NULL,
    id_turno         INT        NOT NULL,
    PRIMARY KEY (matricula, id_turno, id_especialidad),
    FOREIGN KEY (matricula, id_especialidad) REFERENCES SE_ESPECIALIZA (matricula, id_especialidad) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (id_turno) REFERENCES TURNO (id_turno) ON UPDATE CASCADE ON DELETE CASCADE
);
 
-- 15. RONDA
CREATE TABLE RONDA (
    cod_ronda  INT     IDENTITY(0,1),
    id_turno   INT     NOT NULL,
    dia_sem    CHAR(2) CHECK(dia_sem IN ('LU', 'MA', 'MI', 'JU', 'VI', 'SA', 'DO')), --mejor para no confundir M y m de Martes y miercoles
    PRIMARY KEY (cod_ronda),
    FOREIGN KEY (id_turno) REFERENCES TURNO (id_turno) ON UPDATE CASCADE ON DELETE CASCADE
);
 
-- 16. ES_PUNTO_DE_CONTROL_DE
CREATE TABLE ES_PUNTO_DE_CONTROL_DE (
    cod_ronda       INT         NOT NULL,
    nro_habitacion  SMALLINT    NOT NULL,
    PRIMARY KEY (cod_ronda, nro_habitacion),
    FOREIGN KEY (cod_ronda) REFERENCES RONDA (cod_ronda) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (nro_habitacion) REFERENCES HABITACION (nro_habitacion) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 14. RECORRIDO
CREATE TABLE RECORRIDO (
    id_recorrido    INT        IDENTITY(0,1),
    fecha_recorrido DATE       NOT NULL,
    hora_recorrido  TIME(0)    NOT NULL,
    cod_ronda       INT        NOT NULL,
    matricula       SMALLINT   NOT NULL,
    id_especialidad TINYINT    NOT NULL,
    PRIMARY KEY (id_recorrido),
    FOREIGN KEY (cod_ronda) REFERENCES RONDA (cod_ronda) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (matricula, id_especialidad) REFERENCES SE_ESPECIALIZA (matricula, id_especialidad) ON UPDATE CASCADE ON DELETE CASCADE
);
 
-- 17. COMENTARIO
CREATE TABLE COMENTARIO (
    id_coment   INT         IDENTITY(0,1),
    texto       VARCHAR(500),
    PRIMARY KEY (id_coment)
);
 
-- 18. REGISTRA
CREATE TABLE REGISTRA (
    id_coment     INT NOT NULL,
    id_int        INT NOT NULL,
    id_recorrido  INT NOT NULL,
    PRIMARY KEY (id_int, id_coment),
    FOREIGN KEY (id_coment) REFERENCES COMENTARIO (id_coment) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (id_int) REFERENCES INTERNACION (id_int) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (id_recorrido) REFERENCES RECORRIDO (id_recorrido) --ON UPDATE CASCADE ON DELETE CASCADE,
);
GO

CREATE TABLE HISTORIAL_PERSONA (
    id_historial      INT IDENTITY(1,1) NOT NULL,
    tipo_doc          VARCHAR(10) NOT NULL,
    nro_doc           INT NOT NULL,
    apellido          VARCHAR(20) NOT NULL,
    nombre_persona    VARCHAR(20) NOT NULL,
    es_paciente       BIT NOT NULL,
    fecha_baja        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (id_historial)
);

CREATE TABLE HISTORIAL_PACIENTE (
    id_historial      INT IDENTITY(1,1) NOT NULL,
    tipo_doc          VARCHAR(10) NOT NULL,
    nro_doc           INT NOT NULL,
    fecha_nacimiento  DATE NOT NULL,
    sexo              CHAR(1) NOT NULL,
    fecha_baja        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (id_historial)
);

CREATE TABLE HISTORIAL_MEDICO (
    id_historial      INT IDENTITY(1,1) NOT NULL,
    matricula         SMALLINT NOT NULL,
    cuil_cuit         VARCHAR(13) NOT NULL,
    foto              VARBINARY(MAX) NOT NULL,
    max_guardias      TINYINT NULL,
    fecha_de_ingreso  DATE NOT NULL,
    tipo_doc          VARCHAR(10) NOT NULL,
    nro_doc           INT NOT NULL,
    fecha_baja        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (id_historial)
);

CREATE TABLE HISTORIAL_INTERNACION (
    id_historial      INT IDENTITY(1,1) NOT NULL,
    id_int            INT NOT NULL,
    fecha_inicio_int  DATE NOT NULL,
    fecha_fin_int     DATE NULL,
    tipo_doc          VARCHAR(10) NOT NULL,
    nro_doc           INT NULL,
    matricula         SMALLINT NULL,
    fecha_baja        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (id_historial)
);
GO

CREATE OR ALTER TRIGGER trg_persona_baja ON PERSONA
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d
          ON d.tipo_doc = i.tipo_doc
         AND d.nro_doc = i.nro_doc
        WHERE d.activo = 1
          AND i.activo = 0
          AND (
              EXISTS (
                  SELECT 1
                  FROM MEDICO m
                  JOIN INTERNACION intn
                    ON intn.matricula = m.matricula
                  WHERE m.tipo_doc = i.tipo_doc
                    AND m.nro_doc = i.nro_doc
                    AND intn.fecha_fin_int IS NULL
              )
              OR EXISTS (
                  SELECT 1
                  FROM INTERNACION intn
                  WHERE intn.tipo_doc = i.tipo_doc
                    AND intn.nro_doc = i.nro_doc
                    AND intn.fecha_fin_int IS NULL
              )
          )
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'No se puede dar de baja: la persona participa en una internacion activa.', 1;
    END;

    INSERT INTO HISTORIAL_PERSONA
        (tipo_doc, nro_doc, apellido, nombre_persona, es_paciente)
    SELECT i.tipo_doc, i.nro_doc, i.apellido, i.nombre_persona, i.es_paciente
    FROM inserted i
    JOIN deleted d
      ON d.tipo_doc = i.tipo_doc
     AND d.nro_doc = i.nro_doc
    WHERE d.activo = 1
      AND i.activo = 0;

    INSERT INTO HISTORIAL_PACIENTE
        (tipo_doc, nro_doc, fecha_nacimiento, sexo)
    SELECT p.tipo_doc, p.nro_doc, p.fecha_nacimiento, p.sexo
    FROM PACIENTE p
    JOIN inserted i
      ON i.tipo_doc = p.tipo_doc
     AND i.nro_doc = p.nro_doc
    JOIN deleted d
      ON d.tipo_doc = i.tipo_doc
     AND d.nro_doc = i.nro_doc
    WHERE d.activo = 1
      AND i.activo = 0;

    INSERT INTO HISTORIAL_MEDICO
        (matricula, cuil_cuit, foto, max_guardias, fecha_de_ingreso, tipo_doc, nro_doc)
    SELECT m.matricula, m.cuil_cuit, m.foto, m.max_guardias, m.fecha_de_ingreso,
           m.tipo_doc, m.nro_doc
    FROM MEDICO m
    JOIN inserted i
      ON i.tipo_doc = m.tipo_doc
     AND i.nro_doc = m.nro_doc
    JOIN deleted d
      ON d.tipo_doc = i.tipo_doc
     AND d.nro_doc = i.nro_doc
    WHERE d.activo = 1
      AND i.activo = 0;

    INSERT INTO HISTORIAL_INTERNACION
        (id_int, fecha_inicio_int, fecha_fin_int, tipo_doc, nro_doc, matricula)
    SELECT intn.id_int, intn.fecha_inicio_int, intn.fecha_fin_int,
           intn.tipo_doc, intn.nro_doc, intn.matricula
    FROM INTERNACION intn
    WHERE EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d
          ON d.tipo_doc = i.tipo_doc
         AND d.nro_doc = i.nro_doc
        WHERE d.activo = 1
          AND i.activo = 0
          AND (
              intn.tipo_doc = i.tipo_doc
              AND intn.nro_doc = i.nro_doc
              OR EXISTS (
                  SELECT 1
                  FROM MEDICO m
                  WHERE m.matricula = intn.matricula
                    AND m.tipo_doc = i.tipo_doc
                    AND m.nro_doc = i.nro_doc
              )
          )
    );
END;
GO

CREATE OR ALTER TRIGGER trg_persona_borrar ON PERSONA
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE pe
    SET activo = 0
    FROM PERSONA pe
    JOIN deleted d
      ON d.tipo_doc = pe.tipo_doc
     AND d.nro_doc = pe.nro_doc;
END;
GO