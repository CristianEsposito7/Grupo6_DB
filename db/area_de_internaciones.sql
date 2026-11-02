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