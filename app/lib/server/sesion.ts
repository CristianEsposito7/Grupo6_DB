import { SignJWT, jwtVerify } from "jose";

export type Rol = "admin" | "medico" | "paciente";

export interface Sesion {
  username: string;
  rol: Rol;
  tipoDoc?: string;
  nroDoc?: string;
}

export const COOKIE_SESION = "sesion";
export const DURACION_SEGUNDOS = 8 * 60 * 60; // 8 horas

export const ROLES: Rol[] = ["admin", "medico", "paciente"];

function clave(): Uint8Array {
  const secreto = process.env.AUTH_SECRET;
  if (!secreto || secreto.length < 32) {
    throw new Error(
      "AUTH_SECRET no está definido o tiene menos de 32 caracteres (ver .env.local)."
    );
  }
  return new TextEncoder().encode(secreto);
}

export async function crearToken(sesion: Sesion): Promise<string> {
  return new SignJWT({ rol: sesion.rol, tipoDoc: sesion.tipoDoc, nroDoc: sesion.nroDoc })
    .setProtectedHeader({ alg: "HS256" })
    .setSubject(sesion.username)
    .setIssuedAt()
    .setExpirationTime(`${DURACION_SEGUNDOS}s`)
    .sign(clave());
}

export async function leerToken(
  token: string | undefined
): Promise<Sesion | null> {
  if (!token) return null;
  const k = clave(); // si falta AUTH_SECRET, que falle fuerte y no en silencio
  try {
    const { payload } = await jwtVerify(token, k, { algorithms: ["HS256"] });
    const rol = payload.rol as Rol;
    if (!payload.sub || payload.sub.length > 50 || !ROLES.includes(rol)) return null;
    const { tipoDoc, nroDoc } = payload;
    if (tipoDoc !== undefined || nroDoc !== undefined) {
      if (typeof tipoDoc !== "string" || !tipoDoc.trim() || tipoDoc.length > 10 || typeof nroDoc !== "string" || !/^\d{7,8}$/.test(nroDoc)) return null;
    }
    return { username: payload.sub, rol, ...(typeof tipoDoc === "string" && typeof nroDoc === "string" ? { tipoDoc, nroDoc } : {}) };
  } catch {
    return null; // firma inválida o token vencido
  }
}
