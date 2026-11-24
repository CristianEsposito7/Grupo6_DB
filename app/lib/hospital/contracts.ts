/** Contratos independientes de SQL, del controlador y de los componentes React. */
export type DiaSemana = "LU" | "MA" | "MI" | "JU" | "VI" | "SA" | "DO";

export interface Documento {
  tipoDoc: string;
  nroDoc: number;
}

export interface Paciente extends Documento {
  apellido: string;
  nombre: string;
  fechaNacimiento: string;
  sexo: "F" | "M";
  activo: boolean;
  internaciones: InternacionPaciente[];
}

export interface InternacionPaciente {
  idInternacion: number;
  fechaInicio: string;
  fechaFin: string | null;
}

export interface Sector {
  idSector: number;
  nombreSector: string;
}

export interface DisponibilidadSector extends Sector {
  cantidadCamasLibres: number;
}

export interface CamaLibre {
  nroHabitacion: number;
  nroCama: number;
  piso: number;
  orientacion: "N" | "S" | "E" | "O";
}

export interface MedicoResumen {
  matricula: number;
  nombre: string;
  apellido: string;
}

export interface Medico extends MedicoResumen {
  documento: Documento;
  /** El adaptador debe consumir el campo acordado fecha_ingreso. YYYY-MM-DD. */
  fechaIngreso: string;
  maxGuardias: number | null;
}

export interface InternacionResumen {
  idInternacion: number;
  paciente: Documento & { nombre: string; apellido: string };
  fechaInicio: string;
  fechaFin: string | null;
  medicoPrincipal: MedicoResumen | null;
}

export interface ComentarioRecorrido {
  idComentario: number;
  idRecorrido: number;
  texto: string | null;
  /** Fecha y hora locales del recorrido: YYYY-MM-DD y HH:mm:ss, sin conversión UTC. */
  fechaRecorrido: string;
  horaRecorrido: string;
  medico: MedicoResumen;
}

export interface Paginacion {
  pagina: number;
  tamanio: number;
}

export interface Pagina<T> extends Paginacion {
  elementos: T[];
  total: number;
}

export interface CamasSector {
  sector: Sector;
  camas: Pagina<CamaLibre>;
}

export interface ComentariosInternacion {
  internacion: InternacionResumen;
  comentarios: Pagina<ComentarioRecorrido>;
}

/**
 * Puerto de lectura. Un adaptador SQL implementa esta interfaz en el servidor.
 * null significa entidad inexistente; una página vacía significa consulta exitosa.
 * Un fallo de conexión debe lanzar un error, nunca producir una lista vacía.
 */
export interface ConsultasHospital {
  consultarDisponibilidad(): Promise<DisponibilidadSector[]>;
  consultarPaciente(tipoDoc: string, nroDoc: number): Promise<Paciente | null>;
  consultarCamasLibres(idSector: number, paginacion: Paginacion): Promise<CamasSector | null>;
  consultarMedico(matricula: number): Promise<Medico | null>;
  consultarComentarios(idInternacion: number, paginacion: Paginacion): Promise<ComentariosInternacion | null>;
}

export type CodigoError = "VALIDACION" | "NO_ENCONTRADO" | "NO_DISPONIBLE" | "INTERNO" | "CONFLICTO" | "NO_AUTORIZADO" | "PROHIBIDO";
export type RespuestaApi<T> =
  | { ok: true; datos: T }
  | { ok: false; error: { codigo: CodigoError; mensaje: string } };
