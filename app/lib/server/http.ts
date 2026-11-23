import type { RespuestaApi } from "../hospital/contracts";
import { ErrorHospital } from "../hospital/service.ts";

export async function responder<T>(consulta: () => Promise<T>): Promise<Response> {
  const headers = { "Cache-Control": "no-store" };
  try {
    return Response.json({ ok: true, datos: await consulta() } satisfies RespuestaApi<T>, { headers });
  } catch (error) {
    const conocido = error instanceof ErrorHospital;
    if (!conocido) console.error("Error interno al responder una consulta:", error);
    const codigo = conocido ? error.codigo : "INTERNO";
    const status = { VALIDACION: 400, NO_ENCONTRADO: 404, NO_DISPONIBLE: 503, INTERNO: 500, CONFLICTO: 409, NO_AUTORIZADO: 401, PROHIBIDO: 403 }[codigo];
    const mensaje = conocido ? error.message : "No se pudo completar la consulta. Intentá nuevamente más tarde.";
    return Response.json({ ok: false, error: { codigo, mensaje } } satisfies RespuestaApi<never>, { status, headers });
  }
}
