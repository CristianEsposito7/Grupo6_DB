import { operaciones, autorizarOperacion } from "@/lib/server/operaciones";
import { validarDocumento } from "@/lib/operaciones/model";
import { responder } from "@/lib/server/http";
import { connection } from "next/server";
export async function GET(request: Request) {
  await connection();
  return responder(async () => {
    await autorizarOperacion(request, false);
    const p = new URL(request.url).searchParams;
    const documento = p.has("tipoDoc") || p.has("nroDoc") ? validarDocumento(Object.fromEntries(p)) : undefined;
    return operaciones.internaciones(documento);
  });
}
