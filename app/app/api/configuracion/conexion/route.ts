import { atenderConexion } from "@/lib/server/connection";

export async function GET(request: Request) { return atenderConexion(request, "leer"); }
export async function POST(request: Request) { return atenderConexion(request, "guardar"); }
