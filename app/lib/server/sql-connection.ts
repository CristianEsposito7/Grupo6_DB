import "server-only";
import type { config as SqlConfig } from "mssql";
import type { ConexionGuardada } from "../connection/contracts";
import { ErrorConexion } from "../connection/validation";

export async function probarConexionSql(config: ConexionGuardada) {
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
    requestTimeout: 8000,
    pool: { min: 0, max: 1, idleTimeoutMillis: 1000 },
    options: { encrypt: config.cifrar, trustServerCertificate: config.confiarCertificado, ...(instancia ? { instanceName: instancia } : {}) },
    ...(config.puerto ? { port: config.puerto } : {}),
    ...(config.autenticacion === "sql" ? { user: config.usuario, password: config.contrasena } : {}),
  };
  if (config.autenticacion === "windows") {
    // Connection string ODBC controlada: nunca aceptar una cadena arbitraria del cliente.
    const escapar = (valor: string) => `{${valor.replaceAll("}", "}}")}}`;
    const destino = `${opciones.server}${instancia ? `\\${instancia}` : `,${config.puerto ?? 1433}`}`;
    opciones.connectionString = `Driver={ODBC Driver 18 for SQL Server};Server=${escapar(destino)};Database=${escapar(config.baseDatos)};Trusted_Connection=Yes;Encrypt=${config.cifrar ? "Yes" : "No"};TrustServerCertificate=${config.confiarCertificado ? "Yes" : "No"};`;
  }
  const pool = new driver.ConnectionPool(opciones);
  pool.on("error", () => { /* Errores del pool no se exponen ni quedan sin manejar. */ });
  try {
    await pool.connect();
    await pool.request().query("SELECT 1 AS conexion_correcta");
  } catch (error) {
    const codigo = (error as { code?: string }).code;
    if (codigo === "ELOGIN") throw new ErrorConexion("SQL Server rechazó la autenticación. Revisá el usuario, la contraseña y los permisos sobre la base.", 503);
    if (codigo === "ETIMEOUT" || codigo === "EINSTLOOKUP") throw new ErrorConexion("No se pudo localizar SQL Server a tiempo. Revisá servidor, instancia o puerto y que TCP/IP esté habilitado.", 503);
    throw new ErrorConexion("No se pudo conectar. Revisá que SQL Server esté iniciado, el destino, los permisos y las opciones de certificado. Para Windows verificá ODBC Driver 18.", 503);
  } finally {
    await pool.close().catch(() => undefined);
  }
}
