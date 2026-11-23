import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { createServer } from "node:net";
import { once } from "node:events";
import { randomBytes } from "node:crypto";
import { SignJWT } from "jose";
import { crearAlmacenConexion } from "../lib/connection/storage.ts";
import { crearPoolSql } from "../lib/server/sql-pool-factory.ts";

if (!process.argv.includes("--base-local-pruebas")) throw new Error("Usar --base-local-pruebas: este ensayo crea y limpia datos sintéticos.");
const config = await crearAlmacenConexion(".local").leer();
assert.ok(config && config.baseDatos === "Hospital" && ["localhost", "127.0.0.1", "."].includes(config.servidor.split("\\")[0]), "Solo Hospital local.");
const pool = await crearPoolSql(config, { max: 3, idleTimeoutMillis: 1000, requestTimeout: 120000 });
pool.on("error", () => {}); await pool.connect();
const driver = (await import(config.autenticacion === "windows" ? "mssql/msnodesqlv8.js" : "mssql")).default;
const listener = createServer().listen(0, "127.0.0.1"); await once(listener, "listening");
const puerto = listener.address().port; await new Promise(resolve => listener.close(resolve));
const origen = `http://127.0.0.1:${puerto}`;
const secret = randomBytes(48).toString("base64url");
const servidor = spawn(process.execPath, ["node_modules/next/dist/bin/next", "start", "--hostname", "127.0.0.1", "--port", String(puerto)], {
  cwd: process.cwd(), env: { ...process.env, AUTH_SECRET: secret, NODE_ENV: "production" }, windowsHide: true, stdio: "ignore",
});
const token = rol => new SignJWT({ rol }).setSubject("prueba-integracion").setProtectedHeader({ alg: "HS256" }).setExpirationTime("10m").sign(new TextEncoder().encode(secret));
const admin = await token("admin");
async function api(ruta, metodo = "GET", datos, status = 200, sesion = admin, origin = origen) {
  const r = await fetch(origen + ruta, { method: metodo, headers: { ...(sesion ? { Cookie: `sesion=${sesion}` } : {}), ...(metodo !== "GET" ? { Origin: origin } : {}), ...(datos ? { "Content-Type": "application/json" } : {}) }, ...(datos ? { body: JSON.stringify(datos) } : {}) });
  const b = await r.json(); assert.equal(r.status, status, `${metodo} ${ruta}: ${b.error?.mensaje ?? b.error ?? "respuesta inesperada"}`);
  return b.datos;
}
let propios = false;
let turnoPrueba;
try {
  for (let i = 0; i < 100; i++) {
    if (servidor.exitCode !== null) throw new Error("El servidor temporal no inició.");
    try { if ((await fetch(origen + "/api/auth")).status === 405) break; } catch {}
    if (i === 99) throw new Error("El servidor no respondió a tiempo.");
    await new Promise(resolve => setTimeout(resolve, 200));
  }
  await api("/api/guardias?anio=2096&mes=2", "GET", undefined, 401, null);
  await api("/api/guardias?anio=2096&mes=2", "GET", undefined, 403, await token("paciente"));
  await api("/api/internaciones/ingreso", "POST", {}, 403, admin, "https://otro.test");
  await api("/api/internaciones/ingreso", "POST", { tipoDoc: "DNI", nroDoc: "invalido", habitacion: 1, cama: 1 }, 400);
  for (const ruta of ["/guardias", "/movimientos", "/pacientes"]) assert.equal((await fetch(origen + ruta, { headers: { Cookie: `sesion=${admin}` } })).status, 200);
  assert.ok(Array.isArray(await api("/api/pacientes")));
  assert.ok(Array.isArray(await api("/api/internaciones")));
  const antes = await api("/api/guardias?anio=2096&mes=2");
  assert.equal(antes.detalle.length, 0);
  // Franja sintética incompatible: el SP debe rechazar antes de generar asignaciones.
  const calendario = await pool.request().query(`
    IF EXISTS (SELECT 1 FROM dbo.TURNO WHERE fecha_turno BETWEEN '2096-02-01' AND '2096-02-29')
      THROW 54302, 'El mes de prueba ya tiene turnos.', 1;
    DECLARE @Insertado TABLE(id_turno INT);
    INSERT dbo.TURNO(fecha_turno,hora_inicio_turno,hora_fin_turno)
      OUTPUT inserted.id_turno INTO @Insertado VALUES('2096-02-01','01:00:00','02:00:00');
    SELECT id_turno FROM @Insertado;
  `);
  turnoPrueba = calendario.recordset[0].id_turno;
  await api("/api/guardias", "POST", { anio: 2096, mes: 2, reemplazar: false }, 409);
  assert.equal((await api("/api/guardias?anio=2096&mes=2")).detalle.length, 0);

  const tx = new driver.Transaction(pool); await tx.begin();
  try {
    await tx.request().query(`
      SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON;
      SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;
      IF EXISTS (SELECT 1 FROM dbo.PERSONA WHERE tipo_doc='TESTHTTP' AND nro_doc=98999998)
         OR EXISTS (SELECT 1 FROM dbo.HABITACION WHERE nro_habitacion=32759)
        THROW 54300, 'Espacio de prueba ocupado.', 1;
      IF EXISTS (SELECT 1 FROM sys.triggers WHERE parent_id=OBJECT_ID('dbo.PERSONA') AND is_disabled=0)
        THROW 54301, 'Usar las pruebas SQL con rollback cuando hay triggers de historial de persona.', 1;
      DECLARE @Sector TINYINT=(SELECT TOP(1) id_sector FROM dbo.SECTOR ORDER BY id_sector);
      INSERT dbo.PERSONA(tipo_doc,nro_doc,apellido,nombre_persona,es_paciente,activo) VALUES('TESTHTTP',98999998,'HTTP','Prueba',1,1);
      INSERT dbo.PACIENTE(tipo_doc,nro_doc,fecha_nacimiento,sexo) VALUES('TESTHTTP',98999998,'1990-01-01','F');
      INSERT dbo.HABITACION(nro_habitacion,piso,orientacion,id_sector) VALUES(32759,1,'N',@Sector);
      INSERT dbo.CAMA(nro_habitacion,nro_cama,estado_cama) VALUES(32759,1,'Libre'),(32759,2,'Libre'),(32759,3,'Libre');
    `);
    await tx.commit(); propios = true;
  } catch(e) { await tx.rollback().catch(() => {}); throw e; }
  const ingreso = { tipoDoc: "TESTHTTP", nroDoc: 98999998, habitacion: 32759, cama: 1, matricula: null };
  const r = await api("/api/internaciones/ingreso", "POST", ingreso);
  assert.equal(r.operacion, "ingreso");
  await api("/api/internaciones/ingreso", "POST", ingreso, 409);
  const particular = await api("/api/pacientes/particular?tipoDoc=TESTHTTP&nroDoc=98999998");
  assert.equal(particular.internaciones.length, 1);
  for (const cama of [2, 3]) {
    await new Promise(resolve => setTimeout(resolve, 1100));
    const traslado = await api("/api/internaciones/traslado", "POST", { idInternacion: r.idInternacion, habitacion: 32759, cama });
    assert.equal(traslado.operacion, "traslado");
  }
  const detalle = await api("/api/internaciones?tipoDoc=TESTHTTP&nroDoc=98999998");
  assert.equal(detalle[0].cama, 3);
  await api("/api/internaciones/egreso", "POST", { idInternacion: r.idInternacion });
  await api("/api/internaciones/egreso", "POST", { idInternacion: r.idInternacion }, 409);
  const camas = await pool.request().query("SELECT estado_cama FROM dbo.CAMA WHERE nro_habitacion=32759;");
  assert.ok(camas.recordset.every(c => c.estado_cama === "Libre"));
  console.log("OK HTTP: páginas, roles, origen, vistas, función, conflicto de guardias sin escrituras parciales, ingreso, dos traslados y egreso.");
} finally {
  try {
    if (turnoPrueba !== undefined) await pool.request().input("id", turnoPrueba).query("DELETE dbo.TURNO WHERE id_turno=@id;");
    if (propios) await pool.request().query(`
      SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON;
      SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;
      DELETE a FROM dbo.ASIGNADO_A a JOIN dbo.INTERNACION i ON i.id_int=a.id_int WHERE i.tipo_doc='TESTHTTP' AND i.nro_doc=98999998;
      DELETE dbo.INTERNACION WHERE tipo_doc='TESTHTTP' AND nro_doc=98999998;
      DELETE dbo.PACIENTE WHERE tipo_doc='TESTHTTP' AND nro_doc=98999998;
      DELETE dbo.PERSONA WHERE tipo_doc='TESTHTTP' AND nro_doc=98999998;
      DELETE dbo.CAMA WHERE nro_habitacion=32759;
      DELETE dbo.HABITACION WHERE nro_habitacion=32759;
    `);
  } finally { servidor.kill(); await pool.close(); }
}
