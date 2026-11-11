-- Listado con la cantidad de camas disponibles de cada sector y
-- el listado de detalle de esas camas ;
USE Hospital;

SELECT   S.nombre_sector,
         COUNT(*) AS cantidad_camas_disponibles
FROM     CAMA AS C
         INNER JOIN
         HABITACION AS H
         ON C.nro_habitacion = H.nro_habitacion
         INNER JOIN
         SECTOR AS S
         ON H.id_sector = S.id_sector
WHERE    C.estado_cama = 'Libre'
GROUP BY S.nombre_sector;

GO

--Detalle de camas disponibles
CREATE OR ALTER PROCEDURE dbo.detalle_camas_disponibles
AS
BEGIN
    SET NOCOUNT ON;

SELECT
    s.id_sector AS idSector,
    s.nombre_sector AS nombreSector,
    h.nro_habitacion AS nroHabitacion,
    h.piso AS piso,
    h.orientacion AS orientacion,
    c.nro_cama AS nroCama,
    c.estado_cama AS estadoCama
    FROM SECTOR AS s
    INNER JOIN HABITACION AS h
        ON s.id_sector = h.id_sector
    INNER JOIN CAMA AS c
        ON h.nro_habitacion = c.nro_habitacion
    WHERE c.estado_cama = 'Libre'
    ORDER BY
        s.nombre_sector,
        h.nro_habitacion,
        c.nro_cama;

END;
GO