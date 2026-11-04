import "server-only";
import { join } from "node:path";
import { crearAlmacenConexion } from "../connection/storage";
import { conexionPublica, ErrorConexion, validarAccesoLocal, validarConexion } from "../connection/validation";
import type { ConexionGuardada, ResultadoConexion } from "../connection/contracts";
import { probarConexionSql } from "./sql-connection";

const almacen = crearAlmacenConexion(join(process.cwd(), ".local"));

export async function atenderConexion(request: Request, accion: "leer" | "guardar" | "probar") {
  const headers = { "Cache-Control": "no-store" };
  try {
    validarAccesoLocal(request);
    let configuracion: ConexionGuardada | null = await almacen.leer();
    let mensaje: string | undefined;
    if (accion !== "leer") {
      if (Number(request.headers.get("content-length")) > 16_384) throw new ErrorConexion("La configuración enviada es demasiado grande.");
      const texto = await request.text();
      if (texto.length > 16_384) throw new ErrorConexion("La configuración enviada es demasiado grande.");
      let datos: unknown;
      try { datos = JSON.parse(texto); } catch { throw new ErrorConexion("La configuración enviada no es válida."); }
      configuracion = validarConexion(datos, configuracion);
      if (accion === "guardar") {
        await almacen.guardar(configuracion);
        mensaje = "Configuración guardada en este servidor. Podés probar la conexión.";
      } else {
        await probarConexionSql(configuracion);
        mensaje = "Conexión exitosa. Se comprobó el acceso a la base de datos. La prueba no guarda cambios.";
      }
    }
    return Response.json({ ok: true, datos: { configuracion: configuracion ? conexionPublica(configuracion) : null, mensaje } } satisfies ResultadoConexion, { headers });
  } catch (error) {
    return Response.json({ ok: false, error: { mensaje: error instanceof ErrorConexion ? error.message : "No se pudo acceder a la configuración local. Revisá los permisos del servidor." } } satisfies ResultadoConexion, { status: error instanceof ErrorConexion ? error.status : 500, headers });
  }
}
