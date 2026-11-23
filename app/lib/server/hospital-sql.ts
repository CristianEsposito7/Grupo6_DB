import "server-only";
import type { ConnectionPool } from "mssql";
import type {
  ConsultasHospital, DisponibilidadSector, InternacionResumen, Paciente, Medico, Paginacion,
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

    consultarPaciente: (tipoDoc, nroDoc) => conPool(async (pool) => {
      const resultado = await pool.request()
        .input("tipo_doc", tipoDoc)
        .input("nro_doc", nroDoc)
        .query<Paciente & {
          idInternacion: number | null;
          fechaInicioInternacion: string | null;
          fechaFinInternacion: string | null;
        }>(`
          SELECT
            pe.tipo_doc AS tipoDoc,
            pe.nro_doc AS nroDoc,
            pe.apellido,
            pe.nombre_persona AS nombre,
            CONVERT(char(10), pa.fecha_nacimiento, 23) AS fechaNacimiento,
            pa.sexo,
            pe.activo,
            i.id_int AS idInternacion,
            CONVERT(char(10), i.fecha_inicio_int, 23) AS fechaInicioInternacion,
            CONVERT(char(10), i.fecha_fin_int, 23) AS fechaFinInternacion
          FROM dbo.PACIENTE AS pa
          INNER JOIN dbo.PERSONA AS pe
            ON pe.tipo_doc = pa.tipo_doc
           AND pe.nro_doc = pa.nro_doc
          LEFT JOIN dbo.INTERNACION AS i
            ON i.tipo_doc = pa.tipo_doc
           AND i.nro_doc = pa.nro_doc
          WHERE pa.tipo_doc = @tipo_doc
            AND pa.nro_doc = @nro_doc
          ORDER BY i.fecha_inicio_int DESC, i.id_int DESC;
        `);

      const primeraFila = resultado.recordset[0];
      if (!primeraFila) return null;

      return {
        tipoDoc: primeraFila.tipoDoc,
        nroDoc: primeraFila.nroDoc,
        apellido: primeraFila.apellido,
        nombre: primeraFila.nombre,
        fechaNacimiento: primeraFila.fechaNacimiento,
        sexo: primeraFila.sexo,
        activo: primeraFila.activo,
        internaciones: resultado.recordset.flatMap((fila) => {
          if (fila.idInternacion === null) return [];
          if (fila.fechaInicioInternacion === null) {
            throw new Error("La internación no tiene fecha de inicio.");
          }
          return [{
            idInternacion: fila.idInternacion,
            fechaInicio: fila.fechaInicioInternacion,
            fechaFin: fila.fechaFinInternacion,
          }];
        }),
      };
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
      // Primero se verifica la internación: una existente sin comentarios debe
      // devolver una página vacía, mientras que una inexistente devuelve null.
      const internacionResult = await pool.request()
        .input("idInternacion", idInternacion)
        .query<FilaInternacion>(`
          SELECT
            i.id_int AS idInternacion,
            p.tipo_doc AS tipoDoc,
            p.nro_doc AS nroDoc,
            p.nombre_persona AS nombre,
            p.apellido AS apellido,
            CONVERT(char(10), i.fecha_inicio_int, 23) AS fechaInicio,
            CONVERT(char(10), i.fecha_fin_int, 23) AS fechaFin,
            i.matricula AS matriculaPrincipal,
            pp.nombre_persona AS nombrePrincipal,
            pp.apellido AS apellidoPrincipal
          FROM INTERNACION i
          JOIN PERSONA p
            ON p.tipo_doc = i.tipo_doc AND p.nro_doc = i.nro_doc
          LEFT JOIN MEDICO mp ON mp.matricula = i.matricula
          LEFT JOIN PERSONA pp
            ON pp.tipo_doc = mp.tipo_doc AND pp.nro_doc = mp.nro_doc
          WHERE i.id_int = @idInternacion;
        `);

      const internacion = internacionResult.recordset[0];
      if (!internacion) return null;

      const desde = desplazamiento(paginacion);
      const comentariosResult = await pool.request()
        .input("idInternacion", idInternacion)
        .input("desde", desde)
        .input("tamanio", paginacion.tamanio)
        .query(`
          SELECT
            (SELECT COUNT(*) ${COMENTARIOS_DE_LA_INTERNACION}) AS total;

          SELECT
            c.id_coment AS idComentario,
            rc.id_recorrido AS idRecorrido,
            c.texto AS texto,
            CONVERT(char(10), rc.fecha_recorrido, 23) AS fechaRecorrido,
            CONVERT(char(8), rc.hora_recorrido, 108) AS horaRecorrido,
            m.matricula AS matricula,
            pe.nombre_persona AS nombre,
            pe.apellido AS apellido
          ${COMENTARIOS_DE_LA_INTERNACION}
          ORDER BY rc.fecha_recorrido DESC, rc.hora_recorrido DESC, c.id_coment DESC
          OFFSET @desde ROWS FETCH NEXT @tamanio ROWS ONLY;
        `);

      const total = Number((comentariosResult.recordsets[0][0] as { total: number | string }).total);
      const filas = comentariosResult.recordsets[1] as Array<{
        idComentario: number;
        idRecorrido: number;
        texto: string | null;
        fechaRecorrido: string;
        horaRecorrido: string;
        matricula: number;
        nombre: string;
        apellido: string;
      }>;

      return {
        internacion: {
          idInternacion: internacion.idInternacion,
          paciente: {
            tipoDoc: internacion.tipoDoc,
            nroDoc: internacion.nroDoc,
            nombre: internacion.nombre,
            apellido: internacion.apellido,
          },
          fechaInicio: internacion.fechaInicio,
          fechaFin: internacion.fechaFin,
          medicoPrincipal: internacion.matriculaPrincipal === null ? null : {
            matricula: internacion.matriculaPrincipal,
            nombre: internacion.nombrePrincipal,
            apellido: internacion.apellidoPrincipal,
          },
        },
        comentarios: {
          elementos: filas.map((f) => ({
            idComentario: f.idComentario,
            idRecorrido: f.idRecorrido,
            texto: f.texto,
            fechaRecorrido: f.fechaRecorrido,
            horaRecorrido: f.horaRecorrido,
            medico: {
              matricula: f.matricula,
              nombre: f.nombre,
              apellido: f.apellido,
            },
          })),
          total,
          pagina: paginacion.pagina,
          tamanio: paginacion.tamanio,
        },
      };
    }),
    
    consultarMedico: (matricula) => conPool(async (pool) => {
      const resultado = await pool.request()
        .input("matricula", matricula)
        .query<Medico & {
          matricula: number;
          tipoDoc: string;
          nroDoc: number;
          apellido: string;
          nombre: string;
          fechaIngreso: string;
          maxGuardias: number | null;
          cuilCuit: string;
          activo: boolean;
        }>(`
          SELECT
            matricula,
            tipo_doc AS tipoDoc,
            nro_doc AS nroDoc,
            apellido,
            nombre_persona AS nombre,
            CONVERT(char(10), fecha_de_ingreso, 23) AS fechaIngreso,
            max_guardias AS maxGuardias,
            cuil_cuit AS cuilCuit,
            activo
          FROM dbo.vw_medicos
          WHERE matricula = @matricula;
        `);

      const fila = resultado.recordset[0];
      if (!fila) return null;

      return {
        matricula: fila.matricula,
        nombre: fila.nombre,
        apellido: fila.apellido,
        documento: {
          tipoDoc: fila.tipoDoc,
          nroDoc: fila.nroDoc,
        },
        fechaIngreso: fila.fechaIngreso,
        maxGuardias: fila.maxGuardias,
      };
    }),
  };
}
