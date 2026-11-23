import { entero, ErrorHospital } from "../hospital/service.ts";

export interface PacienteVista {
  tipoDoc: string; nroDoc: number; nombre: string; apellido: string;
  fechaNacimiento: string; sexo: string; activo: boolean;
}
export interface DetalleInternacion {
  idInternacion: number; tipoDoc: string; nroDoc: number; paciente: string;
  fechaInicio: string; fechaFin: string | null; matricula: number | null; medico: string | null;
  habitacion: number | null; cama: number | null;
}
export interface Guardia {
  fecha: string; franja: number; inicio: string; fin: string;
  idEspecialidad: number; especialidad: string; matricula: number; medico: string;
}
export interface ResumenGuardia { especialidad: string; matricula: number; medico: string; cantidad: number }
export interface GuardiasMes { detalle: Guardia[]; resumen: ResumenGuardia[] }
export interface Mes { anio: number; mes: number }
export interface Generacion extends Mes { reemplazar: boolean }
export interface Ingreso {
  tipoDoc: string; nroDoc: number; habitacion: number; cama: number; matricula: number | null;
}
export interface Traslado { idInternacion: number; habitacion: number; cama: number }
export interface Movimiento { idInternacion: number; operacion: "ingreso" | "traslado" | "egreso" }

function objeto(v: unknown): Record<string, unknown> {
  if (!v || typeof v !== "object" || Array.isArray(v)) throw new ErrorHospital("VALIDACION", "Formulario inválido.");
  return v as Record<string, unknown>;
}
function numero(v: unknown, campo: string, min: number, max: number) {
  if (typeof v !== "number" && typeof v !== "string") throw new ErrorHospital("VALIDACION", `${campo}: falta un número válido.`);
  return entero(String(v), campo, min, max);
}
export function validarMes(v: unknown): Mes {
  const d = objeto(v);
  return { anio: numero(d.anio, "Año", 1900, 9998), mes: numero(d.mes, "Mes", 1, 12) };
}
export function validarGeneracion(v: unknown): Generacion {
  const d = objeto(v);
  if (d.reemplazar !== undefined && typeof d.reemplazar !== "boolean") throw new ErrorHospital("VALIDACION", "Reemplazar debe ser verdadero o falso.");
  return { ...validarMes(d), reemplazar: d.reemplazar === true };
}
export function validarDocumento(v: unknown) {
  const d = objeto(v);
  const tipo = typeof d.tipoDoc === "string" ? d.tipoDoc.trim() : "";
  if (!tipo || tipo.length > 10 || /[\u0000-\u001f]/.test(tipo)) throw new ErrorHospital("VALIDACION", "Tipo de documento inválido (hasta 10 caracteres).");
  return { tipoDoc: tipo, nroDoc: numero(d.nroDoc, "Documento", 1000000, 99999999) };
}
function cama(d: Record<string, unknown>) {
  return { habitacion: numero(d.habitacion, "Habitación", 1, 32767), cama: numero(d.cama, "Cama", 1, 255) };
}
export function validarIngreso(v: unknown): Ingreso {
  const d = objeto(v);
  return { ...validarDocumento(d), ...cama(d), matricula: d.matricula === null || d.matricula === undefined || d.matricula === "" ? null : numero(d.matricula, "Matrícula", 0, 32767) };
}
export function validarId(v: unknown) { return numero(objeto(v).idInternacion, "Internación", 0, 2147483647); }
export function validarTraslado(v: unknown): Traslado { return { idInternacion: validarId(v), ...cama(objeto(v)) }; }

/** Solo se muestran mensajes propios conocidos; nunca mensajes SQL crudos ni credenciales. */
export function errorOperacion(error: unknown): ErrorHospital {
  if (error instanceof ErrorHospital) return error;
  const e = error as { number?: number; code?: string; name?: string } | null;
  const mensajes: Record<number, string> = {
    51000: "Año o mes inválidos.", 51001: "Otra sesión está generando ese mes. Intentá nuevamente.",
    51002: "No hay especialidades cargadas.", 51003: "El mes contiene turnos fuera de las tres franjas del generador.",
    51004: "El calendario tiene turnos duplicados.", 51005: "El mes ya tiene guardias. Confirmá Reemplazar para regenerarlas.",
    51006: "No se puede regenerar un mes con recorridos registrados.",
    51007: "No se pudieron crear los tres turnos diarios.",
    51008: "Hay fechas con menos de tres médicos disponibles por especialidad.",
    51009: "No alcanza la disponibilidad para cubrir días consecutivos sin repetir médicos.",
    51010: "La capacidad mensual de una especialidad no alcanza.",
    51011: "El planificador no encontró una distribución. Se revirtió la generación; puede existir otra combinación posible.",
    51012: "No se encontró un candidato elegible. Se revirtió la generación.",
    51013: "La propuesta no cubre todos los turnos y especialidades.",
    51014: "La propuesta repite un médico en el mismo día.", 51015: "La propuesta contiene guardias consecutivas.",
    51016: "La propuesta asigna guardias durante vacaciones.", 51017: "La propuesta supera un máximo mensual.",
    53000: "Datos de movimiento inválidos.", 53001: "Otra sesión está realizando un movimiento. Intentá nuevamente.",
    53002: "El paciente no existe o está inactivo.", 53003: "El paciente ya tiene una internación abierta.",
    53004: "El médico no existe, está inactivo o es el propio paciente.", 53005: "La cama destino no existe o no está libre.",
    53006: "La internación no existe o ya está cerrada.", 53007: "La internación no tiene cama asignada.",
    53008: "La cama destino es la cama actual.", 53009: "Esperá un segundo antes de otro traslado; revisá también la fecha de la última asignación.",
    53010: "La cama actual no figura ocupada. Revisá su estado antes de continuar.",
    53011: "El egreso precede al inicio o a la historia registrada.",
  };
  if (e?.number && mensajes[e.number]) return new ErrorHospital(e.number === 51000 || e.number === 53000 ? "VALIDACION" : "CONFLICTO", mensajes[e.number]);
  if ([207, 208, 2812].includes(e?.number ?? 0)) return new ErrorHospital("NO_DISPONIBLE", "Faltan objetos o columnas de la integración SQL. Aplicá los scripts de instalación.");
  if (e?.number === 229) return new ErrorHospital("PROHIBIDO", "La cuenta SQL no tiene permisos para esta operación.");
  if ([2601, 2627, 547, 1205, 1222].includes(e?.number ?? 0)) return new ErrorHospital("CONFLICTO", "Conflicto de datos o concurrencia. Actualizá la información e intentá nuevamente.");
  if (e?.name === "ConnectionError" || ["ELOGIN", "ESOCKET", "ETIMEOUT", "ECONNCLOSED", "ENOTOPEN"].includes(e?.code ?? "")) return new ErrorHospital("NO_DISPONIBLE", "No se pudo confirmar la operación con SQL Server. Consultá el estado antes de reintentar.");
  return new ErrorHospital("INTERNO", "No se pudo completar la operación. Consultá el estado antes de reintentar.");
}
