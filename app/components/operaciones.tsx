"use client";

import { useRef, useState } from "react";
import type { DetalleInternacion, GuardiasMes, Movimiento, PacienteVista } from "@/lib/operaciones/model";

async function api<T>(url: string, datos?: unknown): Promise<T> {
  const r = await fetch(url, datos === undefined ? { cache: "no-store" } : {
    method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(datos),
  });
  const body = await r.json();
  if (!r.ok || !body.ok) throw new Error(body.error?.mensaje ?? body.error ?? "No se pudo completar la operación.");
  return body.datos;
}
const mensaje = (e: unknown) => e instanceof Error ? e.message : "No se pudo contactar con el servidor. Consultá el estado antes de reintentar.";

function TablaInternaciones({ datos }: { datos: DetalleInternacion[] }) {
  return datos.length ? <div className="table-wrap"><table><caption>Detalle de internaciones</caption><thead><tr><th>ID</th><th>Paciente</th><th>Inicio</th><th>Egreso</th><th>Médico principal</th><th>Última cama asignada</th></tr></thead><tbody>{datos.map(i => <tr key={i.idInternacion}><td>{i.idInternacion}</td><td>{i.paciente}<small>{i.tipoDoc} {i.nroDoc}</small></td><td>{i.fechaInicio}</td><td>{i.fechaFin ?? "Abierta"}</td><td>{i.medico ?? "Sin asignar"}</td><td>{i.habitacion === null ? "Sin asignación" : `${i.habitacion} / ${i.cama}`}{i.fechaFin && <small>Histórica; no indica ocupación actual</small>}</td></tr>)}</tbody></table></div> : <p className="notice">No hay internaciones registradas.</p>;
}

export function GuardiasMensuales() {
  const [mes, setMes] = useState("");
  const [reemplazar, setReemplazar] = useState(false);
  const [resultado, setResultado] = useState<{ mes: string; datos: GuardiasMes } | null>(null);
  const [pendiente, setPendiente] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [aviso, setAviso] = useState<string | null>(null);
  const ocupado = useRef(false);
  async function ejecutar(generar: boolean) {
    if (ocupado.current) return;
    ocupado.current = true; setPendiente(true); setError(null); setAviso(null); setResultado(null);
    const [anio, numeroMes] = mes.split("-").map(Number);
    try {
      const datos = await api<GuardiasMes>(generar ? "/api/guardias" : `/api/guardias?anio=${anio}&mes=${numeroMes}`, generar ? { anio, mes: numeroMes, reemplazar } : undefined);
      setResultado({ mes, datos });
      setAviso(generar ? "Guardias generadas y guardadas correctamente." : "Planificación guardada consultada.");
      if (generar) setReemplazar(false);
    } catch (e) { setError(mensaje(e)); }
    finally { ocupado.current = false; setPendiente(false); }
  }
  return <section className="panel">
    <h2>Planificación mensual</h2><p>Tres franjas diarias: 00:00–07:59:59, 08:00–15:59:59 y 16:00–23:59:59. Un médico por especialidad y franja.</p>
    <form className="connection-form" onSubmit={e => { e.preventDefault(); const boton = (e.nativeEvent as SubmitEvent).submitter as HTMLButtonElement | null; void ejecutar(boton?.value === "generar"); }}>
      <fieldset disabled={pendiente}><legend className="sr-only">Mes a planificar</legend>
        <label htmlFor="guardias-mes">Mes y año</label><input id="guardias-mes" type="month" min="1900-01" max="9998-12" required value={mes} onChange={e => { setMes(e.target.value); setResultado(null); setAviso(null); setError(null); setReemplazar(false); }} />
        <label className="check-label"><input type="checkbox" checked={reemplazar} onChange={e => setReemplazar(e.target.checked)} />Confirmo reemplazar todas las guardias existentes del mes al generar.</label>
        <p className="help">Si el mes tiene recorridos registrados, no se permite regenerarlo. La generación puede tardar; si se interrumpe la conexión, consultá el mes antes de reintentar.</p>
        <div className="connection-actions"><button type="submit" value="consultar" className="secondary">Consultar mes</button><button type="submit" value="generar">{reemplazar ? "Reemplazar guardias del mes" : "Generar guardias"}</button></div>
      </fieldset>
    </form>
    {pendiente && <p className="notice" role="status">Procesando el mes…</p>}{error && <p className="notice error" role="alert">{error}</p>}{aviso && <p className="notice success" role="status">{aviso}</p>}
    {resultado && <><h3>Mes {resultado.mes}</h3>{resultado.datos.detalle.length ? <>
      <div className="table-wrap"><table><caption>Resumen por médico y especialidad</caption><thead><tr><th>Especialidad</th><th>Médico</th><th>Matrícula</th><th>Guardias</th></tr></thead><tbody>{resultado.datos.resumen.map(r => <tr key={`${r.especialidad}-${r.matricula}`}><td>{r.especialidad}</td><td>{r.medico}</td><td>{r.matricula}</td><td>{r.cantidad}</td></tr>)}</tbody></table></div>
      <div className="table-wrap"><table><caption>Detalle de guardias</caption><thead><tr><th>Fecha</th><th>Franja</th><th>Horario</th><th>Especialidad</th><th>Médico</th></tr></thead><tbody>{resultado.datos.detalle.map((g, i) => <tr key={`${g.fecha}-${g.franja}-${g.idEspecialidad}-${g.matricula}-${i}`}><td>{g.fecha}</td><td>{g.franja}</td><td>{g.inicio}–{g.fin}</td><td>{g.especialidad}</td><td>{g.medico} ({g.matricula})</td></tr>)}</tbody></table></div>
    </> : <p className="notice">El mes no tiene guardias asignadas.</p>}</>}
  </section>;
}

export function MovimientosPacientes() {
  const [accion, setAccion] = useState("ingreso");
  const [form, setForm] = useState({ tipoDoc: "DNI", nroDoc: "", matricula: "", idInternacion: "", habitacion: "", cama: "" });
  const [lista, setLista] = useState<DetalleInternacion[] | null>(null);
  const [pendiente, setPendiente] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [aviso, setAviso] = useState<string | null>(null);
  const ocupado = useRef(false);
  const confirmacion = useRef<HTMLDialogElement | null>(null);
  async function consultar() {
    if (ocupado.current) return;
    ocupado.current = true; setPendiente(true); setError(null);
    try { setLista(await api<DetalleInternacion[]>("/api/internaciones")); }
    catch(e) { setError(mensaje(e)); }
    finally { ocupado.current = false; setPendiente(false); }
  }
  async function guardar() {
    if (ocupado.current) return;
    ocupado.current = true; setPendiente(true); setError(null); setAviso(null);
    try {
      const datos = accion === "ingreso" ? { tipoDoc: form.tipoDoc, nroDoc: form.nroDoc, habitacion: form.habitacion, cama: form.cama, matricula: form.matricula || null } : accion === "traslado" ? { idInternacion: form.idInternacion, habitacion: form.habitacion, cama: form.cama } : { idInternacion: form.idInternacion };
      const r = await api<Movimiento>(`/api/internaciones/${accion}`, datos);
      setAviso(`${r.operacion === "ingreso" ? "Ingreso" : r.operacion === "traslado" ? "Traslado" : "Egreso"} confirmado para la internación #${r.idInternacion}.`);
      setForm(f => ({ ...f, idInternacion: String(r.idInternacion) }));
      setLista(null);
      confirmacion.current?.close();
    } catch(e) { confirmacion.current?.close(); setError(mensaje(e)); }
    finally { ocupado.current = false; setPendiente(false); }
  }
  function campo(c: keyof typeof form, titulo: string, min?: number, max?: number, opcional = false) {
    return <div><label htmlFor={`mov-${c}`}>{titulo}</label><input id={`mov-${c}`} value={form[c]} type={c === "tipoDoc" ? "text" : "number"} maxLength={c === "tipoDoc" ? 10 : undefined} min={min} max={max} step={c === "tipoDoc" ? undefined : 1} required={!opcional} onChange={e => setForm(f => ({ ...f, [c]: e.target.value }))} /></div>;
  }
  return <>
    <section className="panel"><h2>Registrar movimiento</h2><p>El ingreso requiere un paciente ya registrado. La cama se identifica por habitación y número. Las fechas se registran con la hora de SQL Server.</p>
      <form className="connection-form" onSubmit={e => { e.preventDefault(); if (accion === "egreso") confirmacion.current?.showModal(); else void guardar(); }}>
        <fieldset disabled={pendiente}><legend className="sr-only">Datos del movimiento</legend>
          <label htmlFor="mov-accion">Operación</label><select id="mov-accion" value={accion} onChange={e => { setAccion(e.target.value); setError(null); setAviso(null); }}><option value="ingreso">Ingreso</option><option value="traslado">Traslado</option><option value="egreso">Egreso</option></select>
          <div className="connection-grid movement-fields">
            {accion === "ingreso" ? <>{campo("tipoDoc", "Tipo de documento")}{campo("nroDoc", "Documento", 1000000, 99999999)}{campo("matricula", "Matrícula principal (opcional)", 0, 32767, true)}</> : campo("idInternacion", "ID de internación", 0, 2147483647)}
            {accion !== "egreso" && <>{campo("habitacion", accion === "traslado" ? "Habitación destino" : "Habitación", 1, 32767)}{campo("cama", "Cama", 1, 255)}</>}
          </div>
          <p className="help">El traslado conserva las asignaciones anteriores. El egreso cierra la internación y libera su última cama. No se puede operar sobre una internación cerrada.</p>
          <button type="submit">{accion === "ingreso" ? "Registrar ingreso" : accion === "traslado" ? "Registrar traslado" : "Registrar egreso"}</button>
        </fieldset>
      </form>
      {pendiente && <p className="notice" role="status">Procesando…</p>}{error && <p className="notice error" role="alert">{error}</p>}{aviso && <p className="notice success" role="status">{aviso}</p>}
    </section>
    <section className="panel"><div className="panel-heading"><h2>Internaciones registradas</h2><button className="secondary" disabled={pendiente} onClick={() => void consultar()}>Actualizar internaciones</button></div>{lista && <TablaInternaciones datos={lista} />}</section>
    <dialog className="movement-dialog" ref={confirmacion} aria-labelledby="confirmar-egreso"><h2 id="confirmar-egreso">Confirmar egreso</h2><p>Se cerrará la internación #{form.idInternacion} y se liberará su cama actual.</p><div className="connection-actions"><button disabled={pendiente} onClick={() => void guardar()}>Confirmar egreso</button><button className="secondary" disabled={pendiente} onClick={() => confirmacion.current?.close()}>Cancelar</button></div></dialog>
  </>;
}

export function VistasPacientes() {
  const [pacientes, setPacientes] = useState<PacienteVista[] | null>(null);
  const [detalle, setDetalle] = useState<{ nombre: string; filas: DetalleInternacion[] } | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [pendiente, setPendiente] = useState(false);
  const ocupado = useRef(false);
  async function cargar(p?: PacienteVista) {
    if (ocupado.current) return;
    ocupado.current = true; setPendiente(true); setError(null); setDetalle(null);
    try {
      if (p) setDetalle({ nombre: `${p.apellido}, ${p.nombre}`, filas: await api<DetalleInternacion[]>(`/api/internaciones?tipoDoc=${encodeURIComponent(p.tipoDoc)}&nroDoc=${p.nroDoc}`) });
      else setPacientes(await api<PacienteVista[]>("/api/pacientes"));
    } catch(e) { setError(mensaje(e)); }
    finally { ocupado.current = false; setPendiente(false); }
  }
  return <section className="panel"><div className="panel-heading"><h2>Pacientes registrados</h2><button className="secondary" disabled={pendiente} onClick={() => void cargar()}>Actualizar pacientes</button></div>
    {pendiente && <p className="notice" role="status">Consultando…</p>}{error && <p className="notice error" role="alert">{error}</p>}
    {pacientes && (pacientes.length ? <div className="table-wrap"><table><caption>Pacientes y estado</caption><thead><tr><th>Documento</th><th>Paciente</th><th>Nacimiento</th><th>Sexo</th><th>Estado</th><th>Historial</th></tr></thead><tbody>{pacientes.map(p => <tr key={`${p.tipoDoc}-${p.nroDoc}`}><td>{p.tipoDoc} {p.nroDoc}</td><td>{p.apellido}, {p.nombre}</td><td>{p.fechaNacimiento}</td><td>{p.sexo}</td><td>{p.activo ? "Activo" : "Inactivo"}</td><td><button className="secondary" disabled={pendiente} onClick={() => void cargar(p)}>Ver internaciones<span className="sr-only"> de {p.apellido}, {p.nombre}</span></button></td></tr>)}</tbody></table></div> : <p className="notice">No hay pacientes registrados.</p>)}
    {detalle && <><h3>Internaciones de {detalle.nombre}</h3><TablaInternaciones datos={detalle.filas} /></>}
  </section>;
}
