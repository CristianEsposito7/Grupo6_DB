import { mkdir, readFile, rename, writeFile, unlink } from "node:fs/promises";
import { join } from "node:path";
import { randomUUID } from "node:crypto";
import type { ConexionGuardada } from "./contracts.ts";
import { validarConexion } from "./validation.ts";

export function crearAlmacenConexion(directorio: string) {
  const archivo = join(directorio, "database.json");
  return {
    async leer(): Promise<ConexionGuardada | null> {
      try {
        const datos = JSON.parse(await readFile(archivo, "utf8"));
        return validarConexion({ ...datos, puerto: datos.puerto === null ? "" : String(datos.puerto) });
      } catch (error) {
        if ((error as NodeJS.ErrnoException).code === "ENOENT") return null;
        throw error;
      }
    },
    async guardar(config: ConexionGuardada) {
      await mkdir(directorio, { recursive: true, mode: 0o700 });
      const temporal = join(directorio, `${randomUUID()}.tmp`);
      try {
        await writeFile(temporal, JSON.stringify(config), { mode: 0o600, flag: "wx" });
        await rename(temporal, archivo);
      } finally {
        await unlink(temporal).catch(() => undefined);
      }
    },
  };
}
