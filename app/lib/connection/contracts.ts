export interface ConexionEditable {
  servidor: string;
  puerto: string;
  baseDatos: string;
  autenticacion: "sql" | "windows";
  usuario: string;
  contrasena: string;
  cifrar: boolean;
  confiarCertificado: boolean;
}

export type ConexionGuardada = Omit<ConexionEditable, "puerto"> & { puerto: number | null };
export type ConexionPublica = Omit<ConexionGuardada, "contrasena"> & { tieneContrasena: boolean };
export interface EstadoConexion {
  configuracion: ConexionPublica | null;
}
export type ResultadoConexion =
  | { ok: true; datos: EstadoConexion & { mensaje?: string } }
  | { ok: false; error: { mensaje: string } };
