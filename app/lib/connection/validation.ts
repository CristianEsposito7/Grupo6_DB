import type { ConexionGuardada, ConexionPublica } from "./contracts.ts";

export class ErrorConexion extends Error {
  readonly status: number;
  constructor(mensaje: string, status = 400) {
    super(mensaje);
    this.status = status;
  }
}

export function validarConexion(valor: unknown, anterior: ConexionGuardada | null = null): ConexionGuardada {
  if (!valor || typeof valor !== "object" || Array.isArray(valor)) throw new ErrorConexion("La configuración no es válida.");
  const datos = valor as Record<string, unknown>;
  for (const campo of ["servidor", "puerto", "baseDatos", "usuario", "contrasena"]) {
    if (typeof datos[campo] !== "string" || datos[campo].length > 512) throw new ErrorConexion(`Revisá el campo ${campo}.`);
  }
  const servidor = (datos.servidor as string).trim();
  const partes = servidor.split("\\");
  if (partes.length > 2 || !/^[a-zA-Z0-9_.:-]{1,253}$/.test(partes[0]) || (partes.length === 2 && !/^[\w$-]{1,128}$/.test(partes[1]))) {
    throw new ErrorConexion("Ingresá un servidor válido, por ejemplo localhost o localhost\\SQLEXPRESS.");
  }
  const baseDatos = (datos.baseDatos as string).trim();
  if (!baseDatos || baseDatos.length > 128 || /[\x00-\x1f]/.test(baseDatos)) throw new ErrorConexion("Ingresá el nombre de la base de datos (hasta 128 caracteres).");
  const textoPuerto = (datos.puerto as string).trim();
  if (textoPuerto && (!/^\d+$/.test(textoPuerto) || Number(textoPuerto) < 1 || Number(textoPuerto) > 65535)) throw new ErrorConexion("El puerto debe estar entre 1 y 65535.");
  if (partes.length === 2 && textoPuerto) throw new ErrorConexion("Usá una instancia con puerto vacío, o un servidor sin instancia con puerto explícito.");
  if (datos.autenticacion !== "sql" && datos.autenticacion !== "windows") throw new ErrorConexion("Elegí un tipo de autenticación válido.");
  if (typeof datos.cifrar !== "boolean" || typeof datos.confiarCertificado !== "boolean") throw new ErrorConexion("Revisá las opciones de cifrado y certificado.");
  const usuario = datos.autenticacion === "sql" ? (datos.usuario as string).trim() : "";
  if (datos.autenticacion === "sql" && !usuario) throw new ErrorConexion("Ingresá el usuario de SQL Server.");
  const puedeConservar = anterior?.autenticacion === "sql" && anterior.servidor === servidor && anterior.baseDatos === baseDatos && anterior.usuario === usuario && anterior.puerto === (textoPuerto ? Number(textoPuerto) : null);
  const contrasena = datos.autenticacion === "windows" ? "" : (datos.contrasena as string) || (puedeConservar ? anterior.contrasena : "");
  if (datos.autenticacion === "sql" && !contrasena) throw new ErrorConexion("Ingresá la contraseña. Al cambiar el destino o usuario hay que ingresarla nuevamente.");
  return { servidor, puerto: textoPuerto ? Number(textoPuerto) : null, baseDatos, autenticacion: datos.autenticacion, usuario, contrasena, cifrar: datos.cifrar, confiarCertificado: datos.confiarCertificado };
}

export function conexionPublica(config: ConexionGuardada): ConexionPublica {
  return { servidor: config.servidor, puerto: config.puerto, baseDatos: config.baseDatos, autenticacion: config.autenticacion, usuario: config.usuario, cifrar: config.cifrar, confiarCertificado: config.confiarCertificado, tieneContrasena: Boolean(config.contrasena) };
}

/** La configuración se administra desde la propia aplicación en localhost. */
export function validarAccesoLocal(request: Request) {
  const interna = new URL(request.url);
  let url: URL;
  try { url = new URL(`${interna.protocol}//${request.headers.get("host") ?? interna.host}`); }
  catch { throw new ErrorConexion("El destino de la solicitud no es válido.", 403); }
  if (!["localhost", "127.0.0.1", "[::1]"].includes(url.hostname)) throw new ErrorConexion("La configuración de conexión solo se administra desde localhost.", 403);
  const origin = request.headers.get("origin");
  if ((origin && origin !== url.origin) || request.headers.get("sec-fetch-site") === "cross-site") throw new ErrorConexion("El origen de la solicitud no está permitido.", 403);
  if (request.method !== "GET" && (!origin || request.headers.get("content-type")?.split(";")[0].trim() !== "application/json")) throw new ErrorConexion("La solicitud debe enviarse desde el formulario de la aplicación.", 403);
}
