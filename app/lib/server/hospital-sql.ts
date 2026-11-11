import "server-only";
import type { ConnectionPool } from "mssql";
import type {
  ConsultasHospital, DisponibilidadSector, InternacionResumen, Paginacion,
} from "../hospital/contracts";
import { ErrorConexion } from "../connection/validation";
import { ErrorHospital } from "../hospital/service";
import { ErrorSinConfiguracion, obtenerPool, reiniciarPool } from "./pool";

const CODIGOS_CONEXION = new Set([
  "ELOGIN", "ESOCKET", "ETIMEOUT", "EINSTLOOKUP", "ECONNCLOSED",
  "ENOTOPEN", "ECONNRESET", "ECONNREFUSED", "ENOTFOUND",
]);

function esFalloDeConexion(e: unknown): boolean {
  if (e instanceof ErrorSinConfiguracion || e instanceof ErrorConexion) return true;
  const err = e as { name?: string; code?: string };
  return err.name === "ConnectionError" || (!!err.code && CODIGOS_CONEXION.has(err.code));
}

async function conPool<T>(fn: (pool: ConnectionPool) => Promise<T>): Promise<T> {
  try {
    return await fn(await obtenerPool());
  } catch (e) {
    if (e instanceof ErrorHospital) throw e;
    if (esFalloDeConexion(e)) {
      if (!(e instanceof ErrorSinConfiguracion)) void reiniciarPool();
      throw new ErrorHospital("NO_DISPONIBLE", "No se pudo acceder a la base de datos.");
    }
    throw e; // error de consulta: el servicio lo convierte en INTERNO, sin exponer SQL
  }
}

const desplazamiento = ({ pagina, tamanio }: Paginacion) => (pagina - 1) * tamanio;

// El mismo FROM/WHERE sirve para contar y para paginar: el total siempre coincide.
const CAMAS_LIBRES_DEL_SECTOR = `
  FROM CAMA c
  JOIN HABITACION h ON h.nro_habitacion = c.nro_habitacion
  WHERE h.id_sector = @idSector AND c.estado_cama = 'Libre'`;

const COMENTARIOS_DE_LA_INTERNACION = `
  FROM REGISTRA rg
  JOIN COMENTARIO c  ON c.id_coment = rg.id_coment
  JOIN RECORRIDO rc  ON rc.id_recorrido = rg.id_recorrido
  JOIN MEDICO m      ON m.matricula = rc.matricula
  JOIN PERSONA pe    ON pe.tipo_doc = m.tipo_doc AND pe.nro_doc = m.nro_doc
  WHERE rg.id_int = @idInternacion`;

interface FilaInternacion {
  idInternacion: number;
  tipoDoc: string;
  nroDoc: number;
  nombre: string;
  apellido: string;
  fechaInicio: string;
  fechaFin: string | null;
  matriculaPrincipal: number | null;
  nombrePrincipal: string;   // null solo si matriculaPrincipal es null
  apellidoPrincipal: string; // idem
}

export function crearAdaptadorSql(): ConsultasHospital {
  return {
    // Q-01
            consultarDisponibilidad: () => conPool(async (pool) => {
            const r = await pool.request().query<DisponibilidadSector>(`
                SELECT
                S.id_sector AS idSector,
                S.nombre_sector AS nombreSector,
                COUNT(*) AS cantidadCamasLibres
                FROM CAMA AS C
                INNER JOIN HABITACION AS H
                ON C.nro_habitacion = H.nro_habitacion
                INNER JOIN SECTOR AS S
                ON H.id_sector = S.id_sector
                WHERE C.estado_cama = 'Libre'
                GROUP BY S.id_sector, S.nombre_sector
                ORDER BY S.id_sector;
            `);

            return r.recordset.map((f) => ({
                idSector: f.idSector,
                nombreSector: f.nombreSector,
                cantidadCamasLibres: f.cantidadCamasLibres,
            }));
            }),

    // Q-02
        consultarCamasLibres: (idSector, paginacion) => conPool(async (pool) => {
        const sector = await pool.request()
            .input("idSector", idSector)
            .query<{ idSector: number; nombreSector: string }>(`
            SELECT
                id_sector AS idSector,
                nombre_sector AS nombreSector
            FROM SECTOR
            WHERE id_sector = @idSector
            `);

        const s = sector.recordset[0];
        if (!s) return null;

        const r = await pool.request()
            .execute("dbo.detalle_camas_disponibles");

        const camasSector = r.recordset.filter(
            (f) => f.idSector === idSector
        );

        const desde = desplazamiento(paginacion);
        const elementos = camasSector.slice(desde, desde + paginacion.tamanio);

        return {
            sector: {
            idSector: s.idSector,
            nombreSector: s.nombreSector,
            },
            camas: {
            elementos: elementos.map((f) => ({
                nroHabitacion: f.nroHabitacion,
                nroCama: f.nroCama,
                piso: f.piso,
                orientacion: f.orientacion,
            })),
            total: camasSector.length,
            pagina: paginacion.pagina,
            tamanio: paginacion.tamanio,
            },
        };
        }),

    // Q-03
    consultarComentarios: (idInternacion, paginacion) => conPool(async (pool) => {
    // TODO: implementar procedimiento almacenado para consultar comentarios.
    throw new Error("Pendiente de implementación: Q-03");
    }),
  };
}
