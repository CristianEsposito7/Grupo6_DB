import { operacionesPara, autorizarOperacion, formulario } from "@/lib/server/operaciones";
import { validarId } from "@/lib/operaciones/model";
import { responder } from "@/lib/server/http";
export async function POST(request: Request) {
  return responder(async () => {
    const sesion = await autorizarOperacion(request);
    return operacionesPara(sesion).egresar(validarId(await formulario(request)));
  });
}
