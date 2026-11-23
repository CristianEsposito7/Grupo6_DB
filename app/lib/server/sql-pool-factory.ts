import "server-only";
import type { config as SqlConfig, ConnectionPool } from "mssql";
import type { ConexionGuardada } from "../connection/contracts";
import { ErrorConexion } from "../connection/validation.ts";

export interface PerfilPool {
  max: number;
  idleTimeoutMillis: number;
  requestTimeout: number;
}

/** Devuelve un pool SIN conectar ODBC en win , es el armado que estaba antes en probarConexionSql**/
export async function crearPoolSql(config: ConexionGuardada, perfil: PerfilPool): Promise<ConnectionPool> {
  let driver: typeof import("mssql");
  try {
    driver = config.autenticacion === "windows" ? (await import("mssql/msnodesqlv8.js")).default : (await import("mssql")).default;
  } catch {
    throw new ErrorConexion("No se pudo cargar el controlador de conexión. Para Windows se requieren msnodesqlv8 y un controlador ODBC de SQL Server.", 503);
  }
  const [host, instancia] = config.servidor.split("\\");
  const opciones: SqlConfig & { connectionString?: string } = {
    server: host === "." ? "localhost" : host,
    database: config.baseDatos,
    connectionTimeout: 8000,
    requestTimeout: perfil.requestTimeout,
    pool: { min: 0, max: perfil.max, idleTimeoutMillis: perfil.idleTimeoutMillis },
    options: { encrypt: config.cifrar, trustServerCertificate: config.confiarCertificado, ...(instancia ? { instanceName: instancia } : {}) },
    ...(config.puerto ? { port: config.puerto } : {}),
    ...(config.autenticacion === "sql" ? { user: config.usuario, password: config.contrasena } : {}),
  };
  if (config.autenticacion === "windows") {
    const escapar = (valor: string) => `{${valor.replaceAll("}", "}}")}}`;
    const destino = `${opciones.server}${instancia ? `\\${instancia}` : `,${config.puerto ?? 1433}`}`;
    opciones.connectionString = `Driver={ODBC Driver 18 for SQL Server};Server=${escapar(destino)};Database=${escapar(config.baseDatos)};Trusted_Connection=Yes;Encrypt=${config.cifrar ? "Yes" : "No"};TrustServerCertificate=${config.confiarCertificado ? "Yes" : "No"};`;
  }
  return new driver.ConnectionPool(opciones);
}
