import { operaciones, autorizarOperacion } from "@/lib/server/operaciones";
import { responder } from "@/lib/server/http";
import { connection } from "next/server";
export async function GET(request: Request) {
  await connection();
  return responder(async () => { await autorizarOperacion(request, false); return operaciones.pacientes(); });
}
