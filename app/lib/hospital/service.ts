import type { ConsultasHospital, Paginacion, CodigoError } from "./contracts.ts";

export class ErrorHospital extends Error {
  readonly codigo: CodigoError;

  constructor(codigo: CodigoError, mensaje: string) {
    super(mensaje);
    this.name = "ErrorHospital";
    this.codigo = codigo;
  }
}

export function entero(valor: string, nombre: string, minimo: number, maximo: number): number {
  if (!/^\d+$/.test(valor) || !Number.isSafeInteger(Number(valor)) || Number(valor) < minimo || Number(valor) > maximo) {
    throw new ErrorHospital("VALIDACION", `${nombre} debe ser un entero entre ${minimo} y ${maximo}.`);
  }
  return Number(valor);
}

export function paginacion(params: URLSearchParams): Paginacion {
  return {
    pagina: entero(params.get("pagina") ?? "1", "La página", 1, 1_000_000),
    tamanio: entero(params.get("tamanio") ?? "20", "El tamaño de página", 1, 100),
  };
}

export function crearConsultasHospital(origen: ConsultasHospital) {
  return {
    disponibilidad: () => origen.consultarDisponibilidad(),
    async camasLibres(id: string, params: URLSearchParams) {
      const idSector = entero(id, "El sector", 0, 255);
      const pagina = paginacion(params);
      const resultado = await origen.consultarCamasLibres(idSector, pagina);
      if (resultado === null) throw new ErrorHospital("NO_ENCONTRADO", "No se encontró el sector.");
      return resultado;
    },
    async comentarios(id: string, params: URLSearchParams) {
      const idInternacion = entero(id, "La internación", 0, 2_147_483_647);
      const pagina = paginacion(params);
      const resultado = await origen.consultarComentarios(idInternacion, pagina);
      if (resultado === null) throw new ErrorHospital("NO_ENCONTRADO", "No se encontró la internación.");
      return resultado;
    },
  };
}
