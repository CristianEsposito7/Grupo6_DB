import assert from "node:assert/strict";
import { test } from "node:test";
import { llamadaAuditada } from "../lib/operaciones/auditoria.ts";
import { crearToken, leerToken } from "../lib/server/sesion.ts";

test("auditoría: autor parametrizado y contexto establecido y limpiado en el mismo batch", () => {
  const autor = "ana'; SELECT 'texto";
  const r = llamadaAuditada("dbo.GenerarGuardiasMensuales", { Anio: 2027, Mes: 1, Reemplazar: false, auditoria_usuario_web: "suplantado" }, autor);
  assert.equal(r.parametros.auditoria_usuario_web, autor);
  assert.ok(!r.texto.includes(autor));
  assert.ok(r.texto.includes("CONVERT(NVARCHAR(128), @auditoria_usuario_web)"));
  assert.ok(r.texto.indexOf("@value=@contexto_usuario") < r.texto.indexOf("EXEC dbo.GenerarGuardiasMensuales"));
  assert.equal((r.texto.match(/@value=NULL/g) ?? []).length, 2);
  assert.ok(r.texto.includes("BEGIN CATCH"));
});
test("auditoría: sin sesión no hay escritura; procedimiento arbitrario rechazado", () => {
  assert.throws(() => llamadaAuditada("dbo.EgresarPaciente", { id_int: 0 }, ""));
  assert.throws(() => llamadaAuditada("dbo.EgresarPaciente; DROP TABLE MEDICO", {}, "admin"));
  assert.throws(() => llamadaAuditada("toString", {}, "admin"));
});
test("sesión: conservar documento del login SQL y rechazar firma ajena", async () => {
  const anterior = process.env.AUTH_SECRET;
  process.env.AUTH_SECRET = "secreto_sintetico_para_prueba_de_sesion_2026";
  try {
    const sesion = { username: "paciente.prueba", rol: "paciente" as const, tipoDoc: "DNI", nroDoc: "99000000" };
    const token = await crearToken(sesion);
    assert.deepEqual(await leerToken(token), sesion);
    process.env.AUTH_SECRET = "otro_secreto_sintetico_para_prueba_2026";
    assert.equal(await leerToken(token), null);
  } finally {
    if (anterior === undefined) delete process.env.AUTH_SECRET; else process.env.AUTH_SECRET = anterior;
  }
});
