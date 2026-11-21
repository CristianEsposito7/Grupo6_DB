import "server-only";
import type { ConsultasHospital } from "../hospital/contracts";
import { crearConsultasHospital } from "../hospital/service";
import { crearAdaptadorSql } from "./hospital-sql";

/** Punto único de composición de las consultas de lectura con el adaptador SQL. */
export const hospital = crearConsultasHospital(crearAdaptadorSql());