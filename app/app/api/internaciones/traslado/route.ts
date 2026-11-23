import { operacionesPara, autorizarOperacion, formulario } from "@/lib/server/operaciones";
import { validarTraslado } from "@/lib/operaciones/model";
import { responder } from "@/lib/server/http";
export async function POST(request: Request) {
  return responder(async () => {
    const sesion = await autorizarOperacion(request);
    return operacionesPara(sesion).trasladar(validarTraslado(await formulario(request)));
  });
}
