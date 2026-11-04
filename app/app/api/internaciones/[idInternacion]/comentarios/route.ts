import { hospital } from "@/lib/server/hospital";
import { responder } from "@/lib/server/http";

export async function GET(request: Request, context: RouteContext<"/api/internaciones/[idInternacion]/comentarios">) {
  const { idInternacion } = await context.params;
  return responder(() => hospital.comentarios(idInternacion, new URL(request.url).searchParams));
}
