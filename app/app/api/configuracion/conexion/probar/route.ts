import { atenderConexion } from "@/lib/server/connection";

export async function POST(request: Request) { return atenderConexion(request, "probar"); }
