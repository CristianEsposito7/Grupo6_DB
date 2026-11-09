import "server-only";
import type { ConsultasHospital } from "../hospital/contracts";
import { crearConsultasHospital, ErrorHospital } from "../hospital/service";
import { crearAdaptadorSql } from "./hospital-sql";

async function pendiente(): Promise<never> {
  throw new ErrorHospital("NO_DISPONIBLE", "Las consultas todavía no están disponibles. Intentá nuevamente más tarde.");
}

/** Punto único de composición: reemplazar por el adaptador SQL acordado. */
const origen: ConsultasHospital = {
  consultarDisponibilidad: pendiente,
  consultarCamasLibres: pendiente,
  consultarComentarios: pendiente,
};

export const hospital = crearConsultasHospital(crearAdaptadorSql());