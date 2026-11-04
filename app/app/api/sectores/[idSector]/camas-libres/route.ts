import { hospital } from "@/lib/server/hospital";
import { responder } from "@/lib/server/http";

export async function GET(request: Request, context: RouteContext<"/api/sectores/[idSector]/camas-libres">) {
  const { idSector } = await context.params;
  return responder(() => hospital.camasLibres(idSector, new URL(request.url).searchParams));
}
