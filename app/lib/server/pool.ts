import "server-only";
import type { ConnectionPool } from "mssql";
import { crearPoolSql } from "./sql-pool-factory"
import { almacenConexion } from "./almacen-conexion";

export class ErrorSinConfiguracion extends Error {
  constructor() { super("No hay una conexión guardada."); }
}

// El planificador mensual puede superar los 15 segundos de las consultas simples.
const PERFIL = { max: 10, idleTimeoutMillis: 30_000, requestTimeout: 120_000 };
const g = globalThis as unknown as { __hospitalPool?: Promise<ConnectionPool> };

export function obtenerPool(): Promise<ConnectionPool> {
  if (g.__hospitalPool) return g.__hospitalPool;
  const intento: Promise<ConnectionPool> = (async () => {
    const config = await almacenConexion.leer();
    if (!config) throw new ErrorSinConfiguracion();
    const pool = await crearPoolSql(config, PERFIL);
    pool.on("error", () => { if (g.__hospitalPool === intento) g.__hospitalPool = undefined; });
    try {
      await pool.connect();
    } catch (e) {
      await pool.close().catch(() => undefined); // no dejar un pool a medio abrir
      throw e;
    }
    return pool;
  })();
  g.__hospitalPool = intento;
  // Un intento fallido no queda cacheado: el próximo pedido reintenta.
  intento.catch(() => { if (g.__hospitalPool === intento) g.__hospitalPool = undefined; });
  return intento;
}

export async function reiniciarPool(): Promise<void> {
  const actual = g.__hospitalPool;
  g.__hospitalPool = undefined;
  const pool = await actual?.catch(() => null);
  await pool?.close().catch(() => undefined);
}
