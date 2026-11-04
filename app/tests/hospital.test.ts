import assert from "node:assert/strict";
import { test } from "node:test";
import type { ConsultasHospital } from "../lib/hospital/contracts.ts";
import { crearConsultasHospital, ErrorHospital, paginacion } from "../lib/hospital/service.ts";
import { validarCama, validarDiaSemana, validarHabitacion, validarMatriculaOpcional, validarNumeroVacacion, validarTurno } from "../lib/hospital/rules.ts";
import { responder } from "../lib/server/http.ts";

function origen(cambios: Partial<ConsultasHospital> = {}): ConsultasHospital {
  return {
    consultarDisponibilidad: async () => [],
    consultarCamasLibres: async () => null,
    consultarComentarios: async () => null,
    ...cambios,
  };
}

test("turnos: permite medianoche, rechaza horas iguales y normaliza segundos", () => {
  assert.deepEqual(validarTurno("22:00", "06:00"), { horaInicio: "22:00:00", horaFin: "06:00:00", cruzaMedianoche: true });
  assert.equal(validarTurno("06:00", "14:00").cruzaMedianoche, false);
  assert.throws(() => validarTurno("08:00", "08:00:00"), ErrorHospital);
  for (const hora of ["24:00", "12:60", "-1:00", "texto"]) assert.throws(() => validarTurno(hora, "06:00"), ErrorHospital);
});

test("numeración y nulabilidad: habitación/cama positivas, sector y vacaciones desde cero, médico opcional", () => {
  assert.deepEqual(validarHabitacion("1", "0"), { nroHabitacion: 1, idSector: 0 });
  assert.deepEqual(validarCama("32767", "255"), { nroHabitacion: 32767, nroCama: 255 });
  assert.equal(validarNumeroVacacion("0"), 0);
  assert.equal(validarMatriculaOpcional(null), null);
  assert.equal(validarMatriculaOpcional(""), null);
  assert.equal(validarMatriculaOpcional("0"), 0);
  for (const ejecutar of [() => validarHabitacion("0", "0"), () => validarHabitacion("1", ""), () => validarCama("1", "0"), () => validarCama("1", "256"), () => validarMatriculaOpcional("-1")]) assert.throws(ejecutar, ErrorHospital);
});

test("rondas: acepta únicamente códigos de dos letras acordados", () => {
  assert.equal(validarDiaSemana("MI"), "MI");
  for (const dia of ["M", "m", "mi", "XX", ""]) assert.throws(() => validarDiaSemana(dia), ErrorHospital);
});

test("API: valida identificador y paginación antes de invocar el adaptador", async () => {
  let llamadas = 0;
  const consultas = crearConsultasHospital(origen({ consultarCamasLibres: async () => { llamadas++; return null; } }));
  for (const id of ["-1", "256", "1.5", "1e2", "1; SELECT", ""]) {
    const response = await responder(() => consultas.camasLibres(id, new URLSearchParams()));
    assert.equal(response.status, 400);
  }
  for (const valor of ["0", "-1", "101", "texto"]) {
    assert.throws(() => paginacion(new URLSearchParams({ tamanio: valor })), ErrorHospital);
  }
  assert.equal(llamadas, 0);
});

test("camas: sector cero y página se transmiten sin perder identidad; cero camas es éxito", async () => {
  const consultas = crearConsultasHospital(origen({
    consultarCamasLibres: async (idSector, pagina) => {
      assert.equal(idSector, 0);
      assert.deepEqual(pagina, { pagina: 2, tamanio: 10 });
      return { sector: { idSector, nombreSector: "Sector de prueba" }, camas: { ...pagina, elementos: [], total: 0 } };
    },
  }));
  const response = await responder(() => consultas.camasLibres("0", new URLSearchParams({ pagina: "2", tamanio: "10" })));
  assert.equal(response.status, 200);
  assert.deepEqual((await response.json()).datos.camas.elementos, []);
  assert.equal(response.headers.get("Cache-Control"), "no-store");
});

test("comentarios: una internación puede no tener médico principal ni comentarios", async () => {
  const consultas = crearConsultasHospital(origen({
    consultarComentarios: async (idInternacion, pagina) => ({
      internacion: { idInternacion, paciente: { tipoDoc: "DNI", nroDoc: 1000000, nombre: "Prueba", apellido: "Prueba" }, fechaInicio: "2026-11-03", fechaFin: null, medicoPrincipal: null },
      comentarios: { ...pagina, elementos: [], total: 0 },
    }),
  }));
  const response = await responder(() => consultas.comentarios("0", new URLSearchParams()));
  assert.equal(response.status, 200);
  const body = await response.json();
  assert.equal(body.datos.internacion.medicoPrincipal, null);
  assert.deepEqual(body.datos.comentarios.elementos, []);
});

test("sector e internación inexistentes generan 404", async () => {
  const consultas = crearConsultasHospital(origen());
  assert.equal((await responder(() => consultas.camasLibres("0", new URLSearchParams()))).status, 404);
  assert.equal((await responder(() => consultas.comentarios("0", new URLSearchParams()))).status, 404);
});

test("fallos de integración generan 503 y no se confunden con listas vacías", async () => {
  const consultas = crearConsultasHospital(origen({ consultarDisponibilidad: async () => { throw new ErrorHospital("NO_DISPONIBLE", "Consulta no disponible."); } }));
  const response = await responder(consultas.disponibilidad);
  assert.equal(response.status, 503);
  assert.deepEqual(await response.json(), { ok: false, error: { codigo: "NO_DISPONIBLE", mensaje: "Consulta no disponible." } });
});

test("errores inesperados no exponen SQL ni credenciales", async () => {
  const response = await responder(async () => { throw new Error("SELECT secreto FROM servidor; password=privado"); });
  assert.equal(response.status, 500);
  const texto = await response.text();
  assert.ok(!texto.includes("SELECT"));
  assert.ok(!texto.includes("password"));
});
