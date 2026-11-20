import "server-only";
import { join } from "node:path";
import { crearAlmacenConexion } from "../connection/storage";

export const almacenConexion = crearAlmacenConexion(join(process.cwd(), ".local")); //exporta la instancia compartida,charlie wont like this