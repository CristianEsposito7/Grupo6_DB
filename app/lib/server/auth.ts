import "server-only";
import bcrypt from "bcryptjs";
import { ErrorSinConfiguracion, obtenerPool } from "./pool";
import { ROLES, type Rol, type Sesion } from "./sesion";

/**
 * Se lanza cuando no se pudo consultar la tabla USUARIO: conexión sin
 * configurar, SQL Server apagado, tabla inexistente, etc. Es distinto de
 * "usuario o contraseña incorrectos", que devuelve null. Quien llama la
 * traduce a un 503 en lugar de un 401.
 */
export class BaseNoDisponible extends Error {
  readonly causa: unknown;
  constructor(mensaje: string, causa?: unknown) {
    super(mensaje);
    this.name = "BaseNoDisponible";
    this.causa = causa;
  }
}

interface FilaUsuario {
  username: string;
  password_hash: string;
  rol: string;
  tipo_doc: string | number | null;
  nro_doc: string | number | null;
}

// Hash válido de una contraseña que nadie conoce. Se compara contra este
// cuando el usuario no existe, para que el tiempo de respuesta no revele
// qué usuarios existen.
const HASH_FALSO = "$2b$12$rPnBk/stjCn1S6ZU.XqNleFT8PJNHPBHvFCThtlTK2gIanv9PDXLa";

// Un usuario puede entrar si su cuenta está activa y, cuando está vinculada
// a una persona, si esa persona también está activa (baja lógica en PERSONA).
const CONSULTA = `
  SELECT u.username, u.password_hash, u.rol, u.tipo_doc, u.nro_doc
  FROM dbo.USUARIO u
  LEFT JOIN dbo.PERSONA p ON p.tipo_doc = u.tipo_doc AND p.nro_doc = u.nro_doc
  WHERE u.username = @username
    AND u.activo = 1
    AND (u.tipo_doc IS NULL OR p.activo = 1)
`;

// Usa el pool compartido de la aplicación (lib/server/pool.ts): no abre una
// conexión nueva por cada intento de login.
async function buscarUsuario(username: string): Promise<FilaUsuario | null> {
  try {
    const pool = await obtenerPool();
    const resultado = await pool
      .request()
      .input("username", username)
      .query<FilaUsuario>(CONSULTA);
    return resultado.recordset[0] ?? null;
  } catch (error) {
    if (error instanceof ErrorSinConfiguracion) {
      throw new BaseNoDisponible("La conexión a la base de datos no está configurada.", error);
    }
    throw new BaseNoDisponible("No se pudo consultar la tabla USUARIO.", error);
  }
}

/**
 * Devuelve la sesión si usuario y contraseña son correctos y la cuenta está
 * habilitada. Devuelve null en cualquier otro caso (no distingue el motivo a
 * propósito, para no revelar qué usuarios existen).
 *
 * Lanza BaseNoDisponible si no se pudo consultar la base, y un Error común si
 * la fila tiene un problema de configuración (rol inexistente en la aplicación
 * o paciente sin documento).
 */
export async function verificarCredenciales(
  username: string,
  password: string
): Promise<Sesion | null> {
  const fila = await buscarUsuario(username);

  const coincide = await bcrypt.compare(password, fila?.password_hash ?? HASH_FALSO);
  if (!fila || !coincide) return null;

  // Estos chequeos van después de la contraseña, para no revelar a quien
  // no se autenticó cómo está configurado cada usuario.
  const rol = fila.rol as Rol;
  if (!ROLES.includes(rol)) {
    throw new Error(
      `USUARIO: "${fila.username}" tiene un rol que la aplicación no conoce ("${fila.rol}"). Roles válidos: ${ROLES.join(", ")}.`
    );
  }
  const tipoDoc = fila.tipo_doc == null ? undefined : String(fila.tipo_doc).trim();
  const nroDoc = fila.nro_doc == null ? undefined : String(fila.nro_doc).trim();
  if (rol === "paciente" && (!tipoDoc || !nroDoc)) {
    throw new Error(`USUARIO: el paciente "${fila.username}" no tiene documento.`);
  }

  return { username: fila.username, rol, tipoDoc, nroDoc };
}
