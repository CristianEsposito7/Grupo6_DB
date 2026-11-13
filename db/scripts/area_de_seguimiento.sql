Use Hospital;
GO
--Listado de comentarios de las visitas médicas a un paciente en una cierta internación

CREATE OR ALTER PROCEDURE dbo.comentarios_internacion
    @tipo_doc VARCHAR(10), 
    @nro_doc INT,
    @id_int INT 
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        r.id_int    AS idInternacion,
        c.id_coment AS idComentario,
        rec.fecha_recorrido AS fechaRecorrido,
        rec.hora_recorrido AS horaRecorrido,
        t.id_turno AS idTurno,
        m.matricula AS matriculaMedico,
        p.apellido AS apellidoMedico,
        p.nombre_persona AS nombreMedico,
        c.texto AS textoComentario
    FROM REGISTRA AS r
    INNER JOIN INTERNACION AS i 
        ON i.tipo_doc = @tipo_doc AND i.nro_doc = @nro_doc
    INNER JOIN COMENTARIO AS c
        ON c.id_comentario = r.id_coment
    INNER JOIN RECORRIDO AS rec 
        ON rec.id_recorrido = r.id_recorrido 
    INNER JOIN RONDA AS ro
        ON ro.cod_ronda = rec.cod_ronda
    INNER JOIN TURNO AS t 
        ON t.id_turno = ro.id_turno
    INNER JOIN MEDICO AS m
        ON rec.matricula = m.matricula
    INNER JOIN PERSONA AS p
        ON m.tipo_doc = p.tipo_doc AND m.nro_doc = p.nro_doc
    WHERE r.id_int = @id_int
    ORDER BY rec.fecha_recorrido ASC, rec.hora_recorrido ASC, c.id_coment ASC;
END;
GO