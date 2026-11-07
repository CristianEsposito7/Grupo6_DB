import { readFile } from "fs/promises";
import path from "path";
import bcrypt from "bcryptjs";
import type { Rol, Sesion } from "./sesion";

interface UsuarioArchivo {
  username: string;
  passwordHash: string;
  rol: Rol;
  activo: boolean;
}

const RUTA_USUARIOS =
  process.env.USUARIOS_PATH ?? path.join(process.cwd(), "app", "data", "usuarios.json");

/**
 * Devuelve la sesión si usuario y contraseña son correctos y el usuario
 * está activo. Devuelve null en cualquier otro caso (no distingue el motivo
 * a propósito, para no revelar qué usuarios existen).
 */
export async function verificarCredenciales(
  username: string,
  password: string
): Promise<Sesion | null> {
  const contenido = await readFile(RUTA_USUARIOS, "utf-8");
  const usuarios: UsuarioArchivo[] = JSON.parse(contenido);

  const usuario = usuarios.find((u) => u.username === username);
  if (!usuario || !usuario.activo) return null;

  const coincide = await bcrypt.compare(password, usuario.passwordHash);
  if (!coincide) return null;

  return { username: usuario.username, rol: usuario.rol };
}
