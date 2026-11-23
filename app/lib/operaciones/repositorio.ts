import type { DetalleInternacion, Generacion, Guardia, GuardiasMes, Ingreso, Mes, Movimiento, PacienteVista, ResumenGuardia, Traslado } from "./model.ts";
import { errorOperacion } from "./model.ts";

export type Fila = Record<string, unknown>;
export type Parametros = Record<string, string | number | boolean | null>;
export interface Resultado { filas: Fila[]; conjuntos: Fila[][] }
export interface Ejecutor {
  consultar(sql: string, parametros?: Parametros): Promise<Resultado>;
  procedimiento(nombre: string, parametros: Parametros): Promise<Resultado>;
}
const fecha = (v: unknown) => v instanceof Date ? v.toISOString().slice(0, 10) : String(v).slice(0, 10);
const hora = (v: unknown) => v instanceof Date ? v.toISOString().slice(11, 19) : String(v).slice(0, 8);
const nombre = (f: Fila) => `${f.apellido}, ${f.nombre_persona}`;
const guardia = (f: Fila): Guardia => ({ fecha: fecha(f.fecha), franja: Number(f.nro_franja), inicio: hora(f.hora_inicio_turno), fin: hora(f.hora_fin_turno), idEspecialidad: Number(f.id_especialidad), especialidad: String(f.nombre_especialidad), matricula: Number(f.matricula), medico: nombre(f) });
const resumen = (detalle: Guardia[]): ResumenGuardia[] => {
  const grupos = new Map<string, ResumenGuardia>();
  for (const g of detalle) {
    const key = `${g.idEspecialidad}:${g.matricula}`;
    const r = grupos.get(key) ?? { especialidad: g.especialidad, matricula: g.matricula, medico: g.medico, cantidad: 0 };
    r.cantidad++; grupos.set(key, r);
  }
  return [...grupos.values()];
};
export function crearRepositorioOperaciones(sql: Ejecutor) {
  async function ejecutar<T>(fn: () => Promise<T>) { try { return await fn(); } catch (e) { throw errorOperacion(e); } }
  async function movimiento(nombre: string, parametros: Parametros): Promise<Movimiento> {
    return ejecutar(async () => {
      const r = await sql.procedimiento(nombre, parametros);
      const f = r.filas[0];
      if (!f || !Number.isInteger(f.idInternacion) || !["ingreso", "traslado", "egreso"].includes(String(f.operacion))) throw new Error("Contrato de movimiento incompatible");
      return { idInternacion: Number(f.idInternacion), operacion: f.operacion as Movimiento["operacion"] };
    });
  }
  return {
    pacientes: () => ejecutar(async (): Promise<PacienteVista[]> => {
      // V-01: consumir la vista entregada, incluida la baja lógica.
      const r = await sql.consultar(`
        SELECT tipo_doc, nro_doc, apellido, nombre_persona,
          CONVERT(char(10), fecha_nacimiento, 23) AS nacimiento, sexo, activo
        FROM dbo.VistaPacientes
        ORDER BY apellido, nombre_persona, tipo_doc, nro_doc;
      `);
      return r.filas.map(f => ({ tipoDoc: String(f.tipo_doc), nroDoc: Number(f.nro_doc), nombre: String(f.nombre_persona), apellido: String(f.apellido), fechaNacimiento: fecha(f.nacimiento), sexo: String(f.sexo), activo: Boolean(f.activo) }));
    }),
    internaciones: (documento?: { tipoDoc: string; nroDoc: number }) => ejecutar(async (): Promise<DetalleInternacion[]> => {
      // V-02: vista de internaciones + última cama, sin confundir historial con ocupación.
      const r = await sql.consultar(`
        SELECT v.*, CONVERT(char(10), v.fecha_inicio_int, 23) AS inicio,
          CONVERT(char(10), v.fecha_fin_int, 23) AS fin, a.nro_habitacion, a.nro_cama
        FROM dbo.VistaDetalleInternacionesPaciente v
        OUTER APPLY (
          SELECT TOP (1) nro_habitacion, nro_cama
          FROM dbo.ASIGNADO_A a
          WHERE a.id_int = v.id_int
          ORDER BY fecha_asignacion DESC, hora_asignacion DESC
        ) a
        ${documento ? "WHERE v.tipo_doc = @tipo AND v.nro_doc = @numero" : ""}
        ORDER BY v.fecha_inicio_int DESC, v.id_int DESC;
      `, documento ? { tipo: documento.tipoDoc, numero: documento.nroDoc } : {});
      return r.filas.map(f => ({ idInternacion: Number(f.id_int), tipoDoc: String(f.tipo_doc), nroDoc: Number(f.nro_doc), paciente: nombre(f), fechaInicio: fecha(f.inicio), fechaFin: f.fin === null ? null : fecha(f.fin), matricula: f.matricula_medico_principal === null ? null : Number(f.matricula_medico_principal), medico: f.matricula_medico_principal === null ? null : `${f.apellido_medico_principal}, ${f.nombre_medico_principal}`, habitacion: f.nro_habitacion === null ? null : Number(f.nro_habitacion), cama: f.nro_cama === null ? null : Number(f.nro_cama) }));
    }),
    guardias: (d: Mes) => ejecutar(async (): Promise<GuardiasMes> => {
      // G-01: consultar lo persistido permite comprobar resultados antes de reintentar.
      const r = await sql.consultar(`
        SELECT CONVERT(char(10), fecha_turno, 23) AS fecha,
          DENSE_RANK() OVER (PARTITION BY fecha_turno ORDER BY hora_inicio_turno) AS nro_franja,
          CONVERT(char(8), hora_inicio_turno, 108) AS hora_inicio_turno,
          CONVERT(char(8), hora_fin_turno, 108) AS hora_fin_turno,
          id_especialidad, nombre_especialidad, matricula,
          apellido_medico AS apellido, nombre_medico AS nombre_persona
        FROM dbo.vw_guardias
        WHERE fecha_turno >= DATEFROMPARTS(@anio, @mes, 1)
          AND fecha_turno <= EOMONTH(DATEFROMPARTS(@anio, @mes, 1))
        ORDER BY fecha_turno, hora_inicio_turno, id_especialidad, matricula;
      `, { anio: d.anio, mes: d.mes });
      const detalle = r.filas.map(guardia);
      return { detalle, resumen: resumen(detalle) };
    }),
    generar: (d: Generacion) => ejecutar(async (): Promise<GuardiasMes> => {
      // G-02: algoritmo y transacción pertenecen al procedimiento entregado.
      const r = await sql.procedimiento("dbo.GenerarGuardiasMensuales", { Anio: d.anio, Mes: d.mes, Reemplazar: d.reemplazar });
      if (!r.conjuntos[0] || !r.conjuntos[1]) throw new Error("Contrato del generador incompatible");
      return { detalle: r.conjuntos[0].map(guardia), resumen: r.conjuntos[1].map(f => ({ especialidad: String(f.nombre_especialidad), matricula: Number(f.matricula), medico: nombre(f), cantidad: Number(f.cantidad_guardias) })) };
    }),
    ingresar: (d: Ingreso) => movimiento("dbo.IngresarPaciente", { tipo_doc: d.tipoDoc, nro_doc: d.nroDoc, nro_habitacion: d.habitacion, nro_cama: d.cama, matricula: d.matricula }),
    trasladar: (d: Traslado) => movimiento("dbo.TrasladarPaciente", { id_int: d.idInternacion, nueva_habitacion: d.habitacion, nueva_cama: d.cama }),
    egresar: (id: number) => movimiento("dbo.EgresarPaciente", { id_int: id }),
  };
}
