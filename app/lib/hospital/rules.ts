import type { DiaSemana } from "./contracts.ts";
import { entero, ErrorHospital } from "./service.ts";

/** Validaciones de aplicación; las garantías de integridad siguen en SQL Server. */
export function validarHabitacion(nroHabitacion: string, idSector: string) {
  return {
    nroHabitacion: entero(nroHabitacion, "La habitación", 1, 32767),
    idSector: entero(idSector, "El sector", 0, 255),
  };
}

export function validarCama(nroHabitacion: string, nroCama: string) {
  return {
    nroHabitacion: entero(nroHabitacion, "La habitación", 1, 32767),
    nroCama: entero(nroCama, "La cama", 1, 255),
  };
}

export function validarNumeroVacacion(valor: string) {
  return entero(valor, "El número de vacación", 0, 2_147_483_647);
}

export function validarMatriculaOpcional(valor: string | null): number | null {
  return valor === null || valor === "" ? null : entero(valor, "La matrícula", 0, 32767);
}

export function validarDiaSemana(valor: string): DiaSemana {
  const dias: readonly string[] = ["LU", "MA", "MI", "JU", "VI", "SA", "DO"];
  if (!dias.includes(valor)) throw new ErrorHospital("VALIDACION", "El día de semana no es válido.");
  return valor as DiaSemana;
}

export function validarTurno(inicio: string, fin: string) {
  const formato = /^(?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d)?$/;
  if (!formato.test(inicio) || !formato.test(fin)) {
    throw new ErrorHospital("VALIDACION", "Ingresá horarios válidos en formato HH:mm o HH:mm:ss.");
  }
  const horaInicio = inicio.length === 5 ? `${inicio}:00` : inicio;
  const horaFin = fin.length === 5 ? `${fin}:00` : fin;
  if (horaInicio === horaFin) throw new ErrorHospital("VALIDACION", "El inicio y el fin del turno deben ser distintos.");
  return { horaInicio, horaFin, cruzaMedianoche: horaFin < horaInicio };
}
