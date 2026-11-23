import "server-only";
import { cookies } from "next/headers";
import type { Fila, Parametros } from "../operaciones/repositorio";
import { crearRepositorioOperaciones } from "../operaciones/repositorio";
import { ErrorHospital } from "../hospital/service";
import { COOKIE_SESION, leerToken } from "./sesion";
import { conPool } from "./hospital-sql";
import type { ConnectionPool } from "mssql";
import type { Sesion } from "./sesion";
import { llamadaAuditada } from "../operaciones/auditoria";

function request(pool: ConnectionPool, parametros: Parametros = {}) {
  const r = pool.request();
  // El controlador elegido por el pool infiere los tipos escalares; no mezclar
  // instancias Request/Transaction de mssql con las de msnodesqlv8.
  for (const [nombre, valor] of Object.entries(parametros)) r.input(nombre, valor);
  return r;
}
export function operacionesPara(sesion?: Sesion) { return crearRepositorioOperaciones({
  consultar: (sql, params) => conPool(async pool => {
    const r = await request(pool, params).query(sql);
    return { filas: r.recordset ?? [], conjuntos: r.recordsets as unknown as Fila[][] };
  }),
  procedimiento: (nombre, params) => conPool(async pool => {
    // No establecer el contexto con una solicitud separada: el pool podría
    // elegir otra conexión o mezclar autores entre usuarios concurrentes.
    const llamada = llamadaAuditada(nombre, params, sesion?.username ?? "");
    const r = await request(pool, llamada.parametros).query(llamada.texto);
    return { filas: r.recordset ?? [], conjuntos: r.recordsets as unknown as Fila[][] };
  }),
}); }
export const operaciones = operacionesPara();

export async function autorizarOperacion(request: Request, admin = true) {
  const sesion = await leerToken((await cookies()).get(COOKIE_SESION)?.value);
  if (!sesion) throw new ErrorHospital("NO_AUTORIZADO", "Iniciá sesión para continuar.");
  if (admin && sesion.rol !== "admin") throw new ErrorHospital("PROHIBIDO", "Esta operación requiere el rol administrador.");
  if (request.method !== "GET") {
    const url = new URL(request.url);
    const origen = `${url.protocol}//${request.headers.get("host") ?? url.host}`;
    if (request.headers.get("origin") !== origen || request.headers.get("sec-fetch-site") === "cross-site") throw new ErrorHospital("PROHIBIDO", "La solicitud debe originarse en esta aplicación.");
  }
  return sesion;
}
export async function formulario(request: Request): Promise<unknown> {
  if (request.headers.get("content-type")?.split(";")[0].trim() !== "application/json") throw new ErrorHospital("VALIDACION", "Enviá el formulario como JSON.");
  const reader = request.body?.getReader();
  if (!reader) throw new ErrorHospital("VALIDACION", "Falta el formulario.");
  let longitud = 0;
  const partes: Uint8Array[] = [];
  while (true) {
    const r = await reader.read();
    if (r.done) break;
    longitud += r.value.length;
    if (longitud > 8192) { await reader.cancel(); throw new ErrorHospital("VALIDACION", "El formulario supera el tamaño permitido."); }
    partes.push(r.value);
  }
  try { return JSON.parse(Buffer.concat(partes).toString("utf8")); }
  catch { throw new ErrorHospital("VALIDACION", "Formulario JSON inválido."); }
}
