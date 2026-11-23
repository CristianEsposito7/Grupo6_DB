import { NextResponse } from "next/server";
import { BaseNoDisponible, verificarCredenciales } from "@/lib/server/auth";
import {
  COOKIE_SESION,
  DURACION_SEGUNDOS,
  crearToken,
} from "@/lib/server/sesion";

// POST /api/auth  → iniciar sesión
export async function POST(request: Request) {
  let cuerpo: { username?: unknown; password?: unknown };
  try {
    cuerpo = await request.json();
  } catch {
    return NextResponse.json({ error: "Solicitud inválida" }, { status: 400 });
  }

  const username =
    typeof cuerpo.username === "string" ? cuerpo.username.trim() : "";
  const password = typeof cuerpo.password === "string" ? cuerpo.password : "";
  if (!username || username.length > 50 || !password || password.length > 1024) {
    return NextResponse.json(
      { error: "Ingresá usuario y contraseña" },
      { status: 400 }
    );
  }

  try {
    const sesion = await verificarCredenciales(username, password);
    if (!sesion) {
      return NextResponse.json(
        { error: "Usuario o contraseña incorrectos" },
        { status: 401 }
      );
    }

    const token = await crearToken(sesion);
    const respuesta = NextResponse.json(sesion);
    respuesta.cookies.set(COOKIE_SESION, token, {
      httpOnly: true, // el JavaScript del navegador no puede leerla
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
      path: "/",
      maxAge: DURACION_SEGUNDOS,
    });
    return respuesta;
  } catch (error) {
    // La base no se pudo consultar: no es un error de credenciales.
    if (error instanceof BaseNoDisponible) {
      console.error(`Login sin base de datos: ${error.message}`, error.causa ?? "");
      return NextResponse.json(
        { error: "No se puede verificar el usuario: la base de datos no está disponible." },
        { status: 503 }
      );
    }
    console.error("Error en el login:", error);
    return NextResponse.json(
      { error: "Error del servidor al iniciar sesión" },
      { status: 500 }
    );
  }
}

// DELETE /api/auth  → cerrar sesión
export async function DELETE() {
  const respuesta = NextResponse.json({ ok: true });
  respuesta.cookies.set(COOKIE_SESION, "", { path: "/", maxAge: 0 });
  return respuesta;
}
