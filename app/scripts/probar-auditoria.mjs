import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { createServer } from "node:net";
import { once } from "node:events";
import { randomBytes } from "node:crypto";
import bcrypt from "bcryptjs";
import { readFile } from "node:fs/promises";
import { crearAlmacenConexion } from "../lib/connection/storage.ts";
import { crearPoolSql } from "../lib/server/sql-pool-factory.ts";
import { consultaAuditada, llamadaAuditada } from "../lib/operaciones/auditoria.ts";

if (!process.argv.includes("--base-local-pruebas")) throw new Error("Se requiere --base-local-pruebas.");
const config = await crearAlmacenConexion(".local").leer();
assert.ok(config && config.baseDatos === "Hospital" && ["localhost", "127.0.0.1", "."].includes(config.servidor.split("\\")[0]));
// Una sola conexión fuerza a ambos usuarios a reutilizar la misma sesión física SQL.
const pool = await crearPoolSql(config, { max: 1, idleTimeoutMillis: 1000, requestTimeout: 120000 });
pool.on("error", () => {}); await pool.connect();
const opciones = `SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON;
  SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;`;
const marca = randomBytes(6).toString("hex");
const usuarios = [`auditoria.a.${marca}`, `auditoria.b.${marca}`];
const password = randomBytes(24).toString("base64url");
const hash = await bcrypt.hash(password, 10);
let servidor;
try {
  for (const usuario of usuarios) await pool.request().input("usuario", usuario).input("hash", hash).query(`${opciones}
    INSERT dbo.USUARIO(username,password_hash,rol) VALUES(@usuario,@hash,'admin');`);
  const listener = createServer().listen(0, "127.0.0.1"); await once(listener, "listening");
  const puerto = listener.address().port; await new Promise(resolve => listener.close(resolve));
  const origen = `http://127.0.0.1:${puerto}`;
  servidor = spawn(process.execPath, ["node_modules/next/dist/bin/next", "start", "--hostname", "127.0.0.1", "--port", String(puerto)], {
    cwd: process.cwd(), env: { ...process.env, AUTH_SECRET: randomBytes(48).toString("base64url"), NODE_ENV: "production" }, windowsHide: true, stdio: "ignore",
  });
  for (let i=0; i<100; i++) {
    if (servidor.exitCode !== null) throw new Error("El servidor temporal no inició.");
    try { if ((await fetch(origen + "/api/auth")).status === 405) break; } catch {}
    if (i === 99) throw new Error("El servidor no respondió.");
    await new Promise(resolve => setTimeout(resolve, 200));
  }
  const autenticados = [];
  assert.equal((await pool.request().query("SELECT COUNT(*) AS total FROM dbo.INTERNACION WHERE id_int=2147483647;")).recordset[0].total, 0);
  for (const usuario of usuarios) {
    const r = await fetch(origen + "/api/auth", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ username: usuario, password }) });
    assert.equal(r.status, 200);
    const sesion = await r.json(); assert.equal(sesion.username, usuario);
    const cookie = r.headers.get("set-cookie")?.split(";")[0]; assert.ok(cookie);
    if (autenticados.length === 0) {
      const medico = (await pool.request().query("SELECT TOP(1) matricula,tipo_doc,nro_doc FROM dbo.MEDICO ORDER BY matricula;")).recordset[0];
      assert.ok(medico, "Falta un médico para probar la integración del PR #18.");
      const paginaMedicos = await fetch(origen + "/medicos", { headers: { Cookie: cookie } });
      assert.equal(paginaMedicos.status, 200);
      const consultaMedico = await fetch(origen + `/api/medicos/particular?matricula=${medico.matricula}`, { headers: { Cookie: cookie } });
      assert.equal(consultaMedico.status, 200);
      const ficha = (await consultaMedico.json()).datos;
      assert.equal(ficha.matricula, medico.matricula);
      assert.equal(ficha.documento.tipoDoc, medico.tipo_doc);
      assert.equal(ficha.documento.nroDoc, medico.nro_doc);
      const invalida = await fetch(origen + "/api/medicos/particular?matricula=32768", { headers: { Cookie: cookie } });
      assert.equal(invalida.status, 400);
    }
    // La ruta usa la sesión real; el usuario enviado en el cuerpo se ignora.
    const fallo = await fetch(origen + "/api/guardias", { method: "POST", headers: { Cookie: cookie, Origin: origen, "Content-Type": "application/json" }, body: JSON.stringify({ anio: 2027, mes: 13, usuario: "suplantado" }) });
    assert.equal(fallo.status, 400);
    const falloSql = await fetch(origen + "/api/internaciones/egreso", { method: "POST", headers: { Cookie: cookie, Origin: origen, "Content-Type": "application/json" }, body: JSON.stringify({ idInternacion: 2147483647, usuario: "suplantado" }) });
    assert.equal(falloSql.status, 409);
    assert.ok((await falloSql.json()).error.mensaje.includes("cerrada"));
    const guardias = await fetch(origen + "/api/guardias?anio=2096&mes=2", { headers: { Cookie: cookie } });
    assert.equal(guardias.status, 200);
    assert.ok(Array.isArray((await guardias.json()).datos.detalle));
    const idComentario = (await pool.request().query("SELECT TOP(1) id_int FROM dbo.INTERNACION ORDER BY id_int;")).recordset[0]?.id_int;
    if (idComentario !== undefined) {
      const comentarios = await fetch(origen + `/api/internaciones/${idComentario}/comentarios`, { headers: { Cookie: cookie } });
      assert.equal(comentarios.status, 200);
      assert.ok(Array.isArray((await comentarios.json()).datos.comentarios.elementos));
    }
    autenticados.push(sesion.username);
  }
  const invalido = await fetch(origen + "/api/auth", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ username: usuarios[0], password: "incorrecta" }) });
  assert.equal(invalido.status, 401);

  async function probarUsuario(usuario) {
    const llamada = consultaAuditada(`
      ${opciones}
      BEGIN TRANSACTION;
      BEGIN TRY
        DECLARE @Matricula SMALLINT=(SELECT TOP(1) matricula FROM dbo.MEDICO ORDER BY matricula);
        IF @Matricula IS NULL THROW 54800, 'Falta un médico para el ensayo.', 1;
        DECLARE @Antes INT=COALESCE((SELECT MAX(id_auditoria) FROM dbo.AUDITORIA_GUARDIAS),0);
        UPDATE dbo.MEDICO SET max_guardias=CASE WHEN max_guardias IS NULL THEN 1 ELSE NULL END WHERE matricula=@Matricula;
        IF NOT EXISTS(SELECT 1 FROM dbo.vw_auditoria_guardias WHERE id_auditoria>@Antes AND usuario=@auditoria_usuario_web AND matricula=@Matricula)
          THROW 54801, 'El autor de auditoría no coincide con el login web.', 1;
        WAITFOR DELAY '00:00:00.100';
        ROLLBACK TRANSACTION;
      END TRY
      BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
      END CATCH;
    `, {}, usuario);
    const request = pool.request();
    for (const [k,v] of Object.entries(llamada.parametros)) request.input(k,v);
    await request.query(llamada.texto);
    const limpio = await pool.request().query("SELECT CONVERT(NVARCHAR(128),SESSION_CONTEXT(N'usuario_web')) AS usuario;");
    assert.equal(limpio.recordset[0].usuario, null);
  }
  // Solicitudes concurrentes, pool de una conexión: ningún autor puede heredarse.
  await Promise.all(autenticados.map(probarUsuario));
  const llamada = llamadaAuditada("dbo.GenerarGuardiasMensuales", { Anio: 2027, Mes: 13, Reemplazar: false }, autenticados[0]);
  const r = pool.request(); for (const [k,v] of Object.entries(llamada.parametros)) r.input(k,v);
  await assert.rejects(() => r.query(llamada.texto));
  assert.equal((await pool.request().query("SELECT CONVERT(NVARCHAR(128),SESSION_CONTEXT(N'usuario_web')) AS usuario;")).recordset[0].usuario, null);

  // Generación real con dos autores y fixtures reversibles: comprobar también
  // el batch que usa la aplicación y los dos resultados del procedimiento.
  let pruebaGuardias = (await readFile(new URL("../../db/scripts/probar_guardias.sql", import.meta.url), "utf8")).replace(/^\uFEFF/, "");
  const primera = llamadaAuditada("dbo.GenerarGuardiasMensuales", { Anio: 2096, Mes: 2, Reemplazar: false }, autenticados[0]);
  const segunda = llamadaAuditada("dbo.GenerarGuardiasMensuales", { Anio: 2096, Mes: 2, Reemplazar: true }, autenticados[1]);
  pruebaGuardias = pruebaGuardias.replace("EXEC dbo.GenerarGuardiasMensuales @Anio=2096,@Mes=2;", primera.texto + `
    IF NOT EXISTS (SELECT 1 FROM dbo.vw_auditoria_guardias WHERE tabla_afectada='HACE_GUARDIA_EN' AND usuario=@auditoria_usuario_web AND fecha_turno BETWEEN '2096-02-01' AND '2096-02-29')
      THROW 54803, 'La generación no registra al primer usuario web.', 1;
  `);
  pruebaGuardias = pruebaGuardias.replace("EXEC dbo.GenerarGuardiasMensuales @Anio=2096,@Mes=2,@Reemplazar=1;", segunda.texto.replaceAll("@auditoria_usuario_web", "@auditoria_segundo_web").replaceAll("@contexto_usuario", "@contexto_usuario_segundo").replace("@Reemplazar=@Reemplazar", "@Reemplazar=1") + `
    IF NOT EXISTS (SELECT 1 FROM dbo.vw_auditoria_guardias WHERE tabla_afectada='HACE_GUARDIA_EN' AND usuario=@auditoria_segundo_web AND operacion='I' AND fecha_turno BETWEEN '2096-02-01' AND '2096-02-29')
      THROW 54804, 'El reemplazo no registra al segundo usuario web.', 1;
  `);
  for (const batch of pruebaGuardias.split(/^\s*GO\s*$/mi).filter(s => s.trim())) {
    const request = pool.request();
    if (batch.includes("@auditoria_usuario_web")) {
      for (const [k,v] of Object.entries(primera.parametros)) request.input(k,v);
      request.input("auditoria_segundo_web",autenticados[1]);
    }
    const resultado = await request.query(batch);
    if (batch.includes("@auditoria_usuario_web")) {
      assert.equal(resultado.recordsets.length, 4);
      assert.ok(resultado.recordsets[0][0].fecha);
      assert.ok(resultado.recordsets[1][0].cantidad_guardias > 0);
    }
  }
  // Sin contexto web debe quedar el login SQL, no el último usuario del pool.
  await pool.request().query(`${opciones}
    BEGIN TRANSACTION;
    DECLARE @Matricula SMALLINT=(SELECT TOP(1) matricula FROM dbo.MEDICO ORDER BY matricula);
    DECLARE @Antes INT=COALESCE((SELECT MAX(id_auditoria) FROM dbo.AUDITORIA_GUARDIAS),0);
    UPDATE dbo.MEDICO SET max_guardias=CASE WHEN max_guardias IS NULL THEN 1 ELSE NULL END WHERE matricula=@Matricula;
    IF NOT EXISTS(SELECT 1 FROM dbo.AUDITORIA_GUARDIAS WHERE id_auditoria>@Antes AND usuario=SUSER_SNAME())
    BEGIN ROLLBACK TRANSACTION; THROW 54802, 'El fallback de usuario SQL falló.', 1; END;
    ROLLBACK TRANSACTION;
  `);
  console.log("OK: login SQL real, dos autores concurrentes, generación/reemplazo auditados, vista canónica, contexto limpio en éxito/error y fallback SQL. Cambios auditados revertidos.");
} finally {
  try {
    for (const usuario of usuarios) await pool.request().input("usuario",usuario).query(`${opciones} DELETE dbo.USUARIO WHERE username=@usuario;`);
  } finally { servidor?.kill(); await pool.close(); }
}
