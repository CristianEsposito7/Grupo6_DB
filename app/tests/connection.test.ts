import assert from "node:assert/strict";
import { test } from "node:test";
import { mkdtemp, rm, readFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { conexionPublica, ErrorConexion, validarAccesoLocal, validarConexion } from "../lib/connection/validation.ts";
import { crearAlmacenConexion } from "../lib/connection/storage.ts";

const datos = { servidor: "localhost", puerto: "1433", baseDatos: "Hospital", autenticacion: "sql", usuario: "usuario_prueba", contrasena: "clave_solo_de_prueba", cifrar: true, confiarCertificado: false };

test("conexión: valida SQL y no devuelve la contraseña", () => {
  const config = validarConexion(datos);
  assert.equal(config.puerto, 1433);
  const publica = conexionPublica(config);
  assert.equal(publica.tieneContrasena, true);
  assert.equal("contrasena" in publica, false);
  assert.ok(!JSON.stringify(publica).includes(datos.contrasena));
});

test("conexión: conserva la contraseña solamente para el mismo destino y usuario", () => {
  const guardada = validarConexion(datos);
  assert.equal(validarConexion({ ...datos, contrasena: "" }, guardada).contrasena, datos.contrasena);
  for (const cambio of [{ servidor: "otro" }, { baseDatos: "Otra" }, { usuario: "otro" }, { puerto: "1434" }]) {
    assert.throws(() => validarConexion({ ...datos, ...cambio, contrasena: "" }, guardada), ErrorConexion);
  }
});

test("conexión: Windows no conserva credenciales SQL y permite instancia sin puerto", () => {
  const config = validarConexion({ ...datos, servidor: "localhost\\SQLEXPRESS", puerto: "", autenticacion: "windows" });
  assert.equal(config.usuario, "");
  assert.equal(config.contrasena, "");
  assert.equal(config.puerto, null);
});

test("conexión: rechaza campos inválidos y combinaciones ambiguas", () => {
  for (const cambio of [{ servidor: "" }, { servidor: "localhost;Password=extra" }, { servidor: "localhost\\SQLEXPRESS" }, { puerto: "0" }, { puerto: "65536" }, { puerto: "1.5" }, { baseDatos: "" }, { usuario: "" }, { contrasena: "" }, { cifrar: "true" }, { autenticacion: "arbitraria" }]) {
    assert.throws(() => validarConexion({ ...datos, ...cambio }), ErrorConexion);
  }
  assert.throws(() => validarConexion(null), ErrorConexion);
});

test("configuración: restringe lectura y escritura a localhost y al mismo origen", () => {
  validarAccesoLocal(new Request("http://localhost:3000/api/configuracion/conexion"));
  validarAccesoLocal(new Request("http://localhost:3000/api/configuracion/conexion", { method: "POST", headers: { Host: "127.0.0.1:3000", Origin: "http://127.0.0.1:3000", "Content-Type": "application/json" } }));
  validarAccesoLocal(new Request("http://localhost:3000/api/configuracion/conexion", { method: "POST", headers: { Origin: "http://localhost:3000", "Content-Type": "application/json" } }));
  for (const request of [
    new Request("http://servidor-publico/api/configuracion/conexion"),
    new Request("http://localhost:3000/api/configuracion/conexion", { headers: { Host: "servidor-publico" } }),
    new Request("http://localhost:3000/api/configuracion/conexion", { headers: { Origin: "https://externo.test" } }),
    new Request("http://localhost:3000/api/configuracion/conexion", { headers: { "Sec-Fetch-Site": "cross-site" } }),
    new Request("http://localhost:3000/api/configuracion/conexion", { method: "POST" }),
    new Request("http://localhost:3000/api/configuracion/conexion", { method: "POST", headers: { Origin: "http://localhost:3000", "Content-Type": "text/plain" } }),
  ]) assert.throws(() => validarAccesoLocal(request), (error: unknown) => error instanceof ErrorConexion && error.status === 403);
});

test("almacenamiento: persiste y reemplaza la configuración fuera de la base de datos", async () => {
  const directorio = await mkdtemp(join(tmpdir(), "hospital-conexion-test-"));
  try {
    const almacen = crearAlmacenConexion(directorio);
    assert.equal(await almacen.leer(), null);
    const config = validarConexion(datos);
    await almacen.guardar(config);
    assert.deepEqual(await crearAlmacenConexion(directorio).leer(), config);
    await almacen.guardar({ ...config, baseDatos: "OtraBase" });
    assert.equal((await almacen.leer())?.baseDatos, "OtraBase");
    assert.equal(JSON.parse(await readFile(join(directorio, "database.json"), "utf8")).baseDatos, "OtraBase");
  } finally {
    // Directorio temporal recién creado por esta prueba, no archivos del proyecto.
    assert.ok(directorio.startsWith(join(tmpdir(), "hospital-conexion-test-")));
    await rm(directorio, { recursive: true, force: true });
  }
});
