import assert from "node:assert/strict";
import { test } from "node:test";
import { validarGeneracion, validarIngreso, validarTraslado, validarId, errorOperacion } from "../lib/operaciones/model.ts";
import { crearRepositorioOperaciones } from "../lib/operaciones/repositorio.ts";
import type { Ejecutor, Resultado } from "../lib/operaciones/repositorio.ts";
import { ErrorHospital } from "../lib/hospital/service.ts";
import { responder } from "../lib/server/http.ts";

const vacio: Resultado = { filas: [], conjuntos: [] };
test("guardias: validar el mismo rango del SP, sin coercionar booleanos", () => {
  assert.deepEqual(validarGeneracion({ anio: "2028", mes: "2" }), { anio: 2028, mes: 2, reemplazar: false });
  for (const d of [{ anio: 1899, mes: 1 }, { anio: 9999, mes: 1 }, { anio: 2027, mes: 0 }, { anio: "1e3", mes: 1 }, { anio: 2027, mes: 2, reemplazar: "false" }]) assert.throws(() => validarGeneracion(d), ErrorHospital);
});
test("movimientos: documento de 10 caracteres, cama positiva, medico opcional e ID cero", () => {
  const d = { tipoDoc: "DOCUMENTO", nroDoc: "99000000", habitacion: 1, cama: 1 };
  assert.equal(validarIngreso(d).matricula, null);
  assert.equal(validarIngreso({ ...d, matricula: 0 }).matricula, 0);
  assert.equal(validarId({ idInternacion: 0 }), 0);
  for (const cambio of [{ cama: 0 }, { habitacion: 0 }, { matricula: -1 }, { nroDoc: "1;SELECT" }, { tipoDoc: "12345678901" }]) assert.throws(() => validarIngreso({ ...d, ...cambio }), ErrorHospital);
  assert.throws(() => validarTraslado({ idInternacion: null, habitacion: 1, cama: 1 }), ErrorHospital);
});
test("repositorio: los movimientos invocan solo los procedimientos y sus parametros", async () => {
  const llamadas: unknown[] = [];
  const sql: Ejecutor = {
    async consultar() { throw new Error("Los movimientos no escriben SQL embebido"); },
    async procedimiento(nombre, params) {
      llamadas.push({ nombre, params });
      const operacion = nombre.includes("Ingresar") ? "ingreso" : nombre.includes("Trasladar") ? "traslado" : "egreso";
      const filas = [{ idInternacion: 0, operacion }];
      return { filas, conjuntos: [filas] };
    },
  };
  const repo = crearRepositorioOperaciones(sql);
  const d = validarIngreso({ tipoDoc: "DNI", nroDoc: 99000000, habitacion: 101, cama: 1 });
  assert.equal((await repo.ingresar(d)).idInternacion, 0);
  await repo.trasladar({ idInternacion: 0, habitacion: 102, cama: 2 });
  await repo.egresar(0);
  assert.deepEqual(llamadas, [
    { nombre: "dbo.IngresarPaciente", params: { tipo_doc: "DNI", nro_doc: 99000000, nro_habitacion: 101, nro_cama: 1, matricula: null } },
    { nombre: "dbo.TrasladarPaciente", params: { id_int: 0, nueva_habitacion: 102, nueva_cama: 2 } },
    { nombre: "dbo.EgresarPaciente", params: { id_int: 0 } },
  ]);
});
test("guardias: mapear los dos resultados del generador, fechas y horas SQL", async () => {
  const sql: Ejecutor = {
    consultar: async () => vacio,
    async procedimiento(nombre, params) {
      assert.equal(nombre, "dbo.GenerarGuardiasMensuales");
      assert.deepEqual(params, { Anio: 2028, Mes: 2, Reemplazar: false });
      return { filas: [], conjuntos: [[{ fecha: new Date("2028-02-29T00:00:00Z"), nro_franja: 1, hora_inicio_turno: new Date("1970-01-01T00:00:00Z"), hora_fin_turno: new Date("1970-01-01T07:59:59Z"), id_especialidad: 0, nombre_especialidad: "Clínica", matricula: 0, apellido: "Prueba", nombre_persona: "Ana" }], [{ nombre_especialidad: "Clínica", matricula: 0, apellido: "Prueba", nombre_persona: "Ana", cantidad_guardias: 1 }]] };
    },
  };
  const r = await crearRepositorioOperaciones(sql).generar({ anio: 2028, mes: 2, reemplazar: false });
  assert.equal(r.detalle[0].fecha, "2028-02-29"); assert.equal(r.detalle[0].fin, "07:59:59"); assert.equal(r.resumen[0].cantidad, 1);
});
test("vistas: los listados consumen los objetos entregados y parametrizan documentos", async () => {
  const sentencias: string[] = [];
  const sql: Ejecutor = { procedimiento: async () => vacio, async consultar(texto, params) {
    sentencias.push(texto);
    if (texto.includes("VistaDetalle")) assert.deepEqual(params, { tipo: "D'NI", numero: 99000000 });
    return vacio;
  } };
  const repo = crearRepositorioOperaciones(sql);
  await repo.pacientes(); await repo.internaciones({ tipoDoc: "D'NI", nroDoc: 99000000 });
  assert.ok(sentencias[0].includes("dbo.VistaPacientes"));
  assert.ok(sentencias[1].includes("dbo.VistaDetalleInternacionesPaciente"));
  assert.ok(!sentencias[1].includes("D'NI"));
  assert.ok(sentencias[1].includes("ORDER BY fecha_asignacion DESC, hora_asignacion DESC"));
});
test("errores: conflictos de procedimientos son 409 y no filtran SQL crudo", async () => {
  const r = await responder(async () => { throw errorOperacion({ number: 53005, message: "SELECT secreto password=privado" }); });
  assert.equal(r.status, 409);
  assert.ok(!(await r.text()).includes("secreto"));
  assert.equal(errorOperacion({ number: 208 }).codigo, "NO_DISPONIBLE");
  assert.equal(errorOperacion({ number: 229 }).codigo, "PROHIBIDO");
  assert.equal(errorOperacion({ code: "ETIMEOUT" }).codigo, "NO_DISPONIBLE");
  assert.ok(errorOperacion({ number: 51011 }).message.includes("otra combinación"));
});
