import { ErrorHospital } from "../hospital/service.ts";
import type { Parametros } from "./repositorio.ts";

const PROCEDIMIENTOS: Record<string, string> = {
  "dbo.GenerarGuardiasMensuales": "EXEC dbo.GenerarGuardiasMensuales @Anio=@Anio, @Mes=@Mes, @Reemplazar=@Reemplazar;",
  "dbo.IngresarPaciente": "EXEC dbo.IngresarPaciente @tipo_doc=@tipo_doc, @nro_doc=@nro_doc, @nro_habitacion=@nro_habitacion, @nro_cama=@nro_cama, @matricula=@matricula;",
  "dbo.TrasladarPaciente": "EXEC dbo.TrasladarPaciente @id_int=@id_int, @nueva_habitacion=@nueva_habitacion, @nueva_cama=@nueva_cama;",
  "dbo.EgresarPaciente": "EXEC dbo.EgresarPaciente @id_int=@id_int;",
};

/** Un solo batch mantiene contexto y escritura en la misma conexión del pool.
 * El usuario proviene de la cookie firmada, nunca del cuerpo ni de un header.
 * La lista de procedimientos es cerrada; los valores se envían como parámetros.
 */
export function llamadaAuditada(nombre: string, parametros: Parametros, usuario: string) {
  const ejecutar = PROCEDIMIENTOS[nombre];
  if (!ejecutar || !Object.hasOwn(PROCEDIMIENTOS, nombre)) throw new ErrorHospital("VALIDACION", "Procedimiento no autorizado.");
  return consultaAuditada(ejecutar, parametros, usuario);
}

/** Para sentencias internas del servidor; no recibe SQL desde rutas HTTP. */
export function consultaAuditada(sql: string, parametros: Parametros, usuario: string) {
  if (!usuario || !usuario.trim() || usuario.length > 50) throw new ErrorHospital("NO_AUTORIZADO", "Falta una sesión web válida para registrar el cambio.");
  return {
    texto: `
      BEGIN TRY
        -- sql_variant no admite NVARCHAR(MAX), que algunos drivers infieren.
        DECLARE @contexto_usuario NVARCHAR(128) = CONVERT(NVARCHAR(128), @auditoria_usuario_web);
        EXEC sys.sp_set_session_context @key=N'usuario_web', @value=@contexto_usuario;
        ${sql}
        EXEC sys.sp_set_session_context @key=N'usuario_web', @value=NULL;
      END TRY
      BEGIN CATCH
        EXEC sys.sp_set_session_context @key=N'usuario_web', @value=NULL;
        THROW;
      END CATCH;
    `,
    parametros: { ...parametros, auditoria_usuario_web: usuario },
  };
}
