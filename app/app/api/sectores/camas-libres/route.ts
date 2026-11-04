import { hospital } from "@/lib/server/hospital";
import { responder } from "@/lib/server/http";

export async function GET(request: Request) {
  // Acceder a la solicitud mantiene esta consulta fuera del prerenderizado.
  new URL(request.url);
  return responder(() => hospital.disponibilidad());
}
