import { NextResponse, type NextRequest } from "next/server";
import { COOKIE_SESION, leerToken } from "@/lib/server/sesion";

// Rutas que solo puede usar el rol "admin"
const SOLO_ADMIN = ["/configuracion", "/api/configuracion", "/guardias", "/api/guardias", "/movimientos", "/api/internaciones/ingreso", "/api/internaciones/traslado", "/api/internaciones/egreso"];

function esApi(pathname: string) {
  return pathname.startsWith("/api/");
}

export async function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const sesion = await leerToken(request.cookies.get(COOKIE_SESION)?.value);

  // Rutas públicas: la pantalla de login y el endpoint de login/logout
  if (pathname === "/login" || pathname === "/api/auth") {
    if (pathname === "/login" && sesion) {
      return NextResponse.redirect(new URL("/", request.url));
    }
    return NextResponse.next();
  }

  // Sin sesión: 401 para la API, redirección al login para las páginas
  if (!sesion) {
    if (esApi(pathname)) {
      return NextResponse.json({ error: "No autenticado" }, { status: 401 });
    }
    const login = new URL("/login", request.url);
    login.searchParams.set("desde", pathname);
    return NextResponse.redirect(login);
  }

  // Con sesión pero sin el rol necesario
  const restringida = SOLO_ADMIN.some(
    (base) => pathname === base || pathname.startsWith(base + "/")
  );
  if (restringida && sesion.rol !== "admin") {
    if (esApi(pathname)) {
      return NextResponse.json({ error: "Sin permisos" }, { status: 403 });
    }
    return NextResponse.redirect(new URL("/", request.url));
  }

  return NextResponse.next();
}

export const config = {
  // Todo menos los archivos internos de Next
  matcher: ["/((?!_next/static|_next/image|favicon.ico).*)"],
};
