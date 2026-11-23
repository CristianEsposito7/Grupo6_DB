import { operaciones, operacionesPara, autorizarOperacion, formulario } from "@/lib/server/operaciones";
import { validarGeneracion, validarMes } from "@/lib/operaciones/model";
import { responder } from "@/lib/server/http";
import { connection } from "next/server";

export async function GET(request: Request) {
  await connection();
  return responder(async () => {
    await autorizarOperacion(request);
    return operaciones.guardias(validarMes(Object.fromEntries(new URL(request.url).searchParams)));
  });
}
export async function POST(request: Request) {
  return responder(async () => {
    const sesion = await autorizarOperacion(request);
    return operacionesPara(sesion).generar(validarGeneracion(await formulario(request)));
  });
}
