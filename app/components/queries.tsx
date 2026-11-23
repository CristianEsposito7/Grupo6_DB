"use client";

import { useEffect, useRef, useState, type FormEvent } from "react";
import type { CamasSector, ComentariosInternacion, DisponibilidadSector, Paciente, Medico, RespuestaApi } from "@/lib/hospital/contracts";

type Estado<T> = { tipo: "inicial" } | { tipo: "cargando" } | { tipo: "error"; mensaje: string } | { tipo: "datos"; datos: T };

function useConsulta<T>() {
  const [estado, setEstado] = useState<Estado<T>>({ tipo: "inicial" });
  const activa = useRef<AbortController | null>(null);
  useEffect(() => () => activa.current?.abort(), []);

  async function consultar(url: string) {
    activa.current?.abort();
    const controller = new AbortController();
    activa.current = controller;
    setEstado({ tipo: "cargando" });
    try {
      const response = await fetch(url, { cache: "no-store", signal: controller.signal });
      const body: RespuestaApi<T> = await response.json();
      if (!controller.signal.aborted) {
        if (body.ok && response.ok) setEstado({ tipo: "datos", datos: body.datos });
        else setEstado({ tipo: "error", mensaje: body.ok ? "No se pudo completar la consulta." : body.error.mensaje });
      }
    } catch {
      if (!controller.signal.aborted) setEstado({ tipo: "error", mensaje: "No se pudo conectar con el servicio. Volvé a intentar la consulta." });
    }
  }
  return { estado, consultar };
}

function EstadoConsulta({ estado }: { estado: Estado<unknown> }) {
  if (estado.tipo === "cargando") return <p role="status" className="notice">Consultando…</p>;
  if (estado.tipo === "error") return <p role="alert" className="notice error">{estado.mensaje}</p>;
  return null;
}

function Paginador({ pagina, tamanio, total, cambiar }: { pagina: number; tamanio: number; total: number; cambiar: (pagina: number) => void }) {
  return <div className="pagination" aria-label="Paginación">
    <button className="secondary" disabled={pagina <= 1} onClick={() => cambiar(pagina - 1)}>Anterior</button>
    <span>Página {pagina} · {total} registros</span>
    <button className="secondary" disabled={pagina * tamanio >= total} onClick={() => cambiar(pagina + 1)}>Siguiente</button>
  </div>;
}

export function ConsultaCamas() {
  const resumen = useConsulta<DisponibilidadSector[]>();
  const detalle = useConsulta<CamasSector>();
  const [sectorSeleccionado, setSectorSeleccionado] = useState<number | null>(null);

  function consultarSector(id: number, pagina = 1) {
    setSectorSeleccionado(id);
    void detalle.consultar(`/api/sectores/${id}/camas-libres?pagina=${pagina}`);
  }

  return <>
    <section className="panel" aria-labelledby="resumen-title">
      <div className="panel-heading"><div><h2 id="resumen-title">Disponibilidad por sector</h2><p>Consultá la cantidad de camas libres y elegí un sector para ver el detalle.</p></div>
        <button onClick={() => void resumen.consultar("/api/sectores/camas-libres")} disabled={resumen.estado.tipo === "cargando"}>Consultar disponibilidad</button>
      </div>
      <EstadoConsulta estado={resumen.estado} />
      {resumen.estado.tipo === "datos" && (resumen.estado.datos.length === 0 ? <p className="notice">No hay sectores registrados.</p> :
        <div className="table-wrap"><table><caption className="sr-only">Camas libres por sector</caption><thead><tr><th>Sector</th><th>Camas libres</th><th>Detalle</th></tr></thead><tbody>
          {resumen.estado.datos.map((sector) => <tr key={sector.idSector}><td>{sector.nombreSector} <span className="muted">#{sector.idSector}</span></td><td><span className="badge">{sector.cantidadCamasLibres}</span></td><td><button className="secondary" aria-pressed={sectorSeleccionado === sector.idSector} onClick={() => consultarSector(sector.idSector)}>Ver camas<span className="sr-only"> de {sector.nombreSector}</span></button></td></tr>)}
        </tbody></table></div>)}
    </section>
    {sectorSeleccionado !== null && <section className="panel" aria-labelledby="detalle-title">
      <h2 id="detalle-title">Camas libres{detalle.estado.tipo === "datos" ? ` · ${detalle.estado.datos.sector.nombreSector}` : " del sector seleccionado"}</h2>
      <EstadoConsulta estado={detalle.estado} />
      {detalle.estado.tipo === "datos" && <>
        {detalle.estado.datos.camas.elementos.length === 0 ? <p className="notice">No hay camas libres en esta página del sector.</p> : <div className="table-wrap"><table><caption className="sr-only">Detalle de camas libres</caption><thead><tr><th>Habitación</th><th>Cama</th><th>Piso</th><th>Orientación</th></tr></thead><tbody>
          {detalle.estado.datos.camas.elementos.map((cama) => <tr key={`${cama.nroHabitacion}-${cama.nroCama}`}><td>{cama.nroHabitacion}</td><td>{cama.nroCama}</td><td>{cama.piso}</td><td>{cama.orientacion}</td></tr>)}
        </tbody></table></div>}
        <Paginador {...detalle.estado.datos.camas} cambiar={(pagina) => consultarSector(sectorSeleccionado, pagina)} />
      </>}
    </section>}
  </>;
}

export function ConsultaPaciente() {
  const consulta = useConsulta<Paciente>();
  const [tipoDoc, setTipoDoc] = useState("DNI");
  const [nroDoc, setNroDoc] = useState("");

  function buscar(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const params = new URLSearchParams({ tipoDoc, nroDoc });
    void consulta.consultar(`/api/pacientes/particular?${params.toString()}`);
  }

  return <>
    <section className="panel" aria-labelledby="buscar-paciente-title">
      <h2 id="buscar-paciente-title">Buscar paciente</h2>
      <form className="query-form" onSubmit={buscar}>
        <div>
          <label htmlFor="tipo-documento">Tipo de documento</label>
          <input id="tipo-documento" type="text" maxLength={10} required value={tipoDoc} onChange={(event) => setTipoDoc(event.target.value)} />
        </div>
        <div>
          <label htmlFor="numero-documento">Número de documento</label>
          <input id="numero-documento" type="number" min={1_000_000} max={99_999_999} step="1" required value={nroDoc} onChange={(event) => setNroDoc(event.target.value)} />
          <p className="help">Ingresá el tipo y número de documento del paciente.</p>
        </div>
        <button disabled={consulta.estado.tipo === "cargando"}>Consultar paciente</button>
      </form>
      <EstadoConsulta estado={consulta.estado} />
    </section>
    {consulta.estado.tipo === "datos" && <section className="panel" aria-labelledby="datos-paciente-title">
      <div className="panel-heading">
        <div>
          <p className="eyebrow">Paciente · {consulta.estado.datos.tipoDoc} {consulta.estado.datos.nroDoc}</p>
          <h2 id="datos-paciente-title">{consulta.estado.datos.apellido}, {consulta.estado.datos.nombre}</h2>
        </div>
        <span className="badge">{consulta.estado.datos.activo ? "Persona activa" : "Persona inactiva"}</span>
      </div>
      <dl className="patient-details">
        <div><dt>Fecha de nacimiento</dt><dd><time dateTime={consulta.estado.datos.fechaNacimiento}>{consulta.estado.datos.fechaNacimiento.split("-").reverse().join("/")}</time></dd></div>
        <div><dt>Sexo</dt><dd>{consulta.estado.datos.sexo}</dd></div>
        <div>
          <dt>Estado de internación</dt>
          <dd>
            {consulta.estado.datos.internaciones.some((internacion) => internacion.fechaFin === null)
              ? "Internado actualmente"
              : "No está internado actualmente"}
          </dd>
        </div>
      </dl>
      <h3 className="mt-6 font-semibold">Internaciones</h3>
      {consulta.estado.datos.internaciones.length === 0
        ? <p className="notice">Este paciente no registra internaciones.</p>
        : <div className="table-wrap"><table>
          <caption className="sr-only">Internaciones del paciente</caption>
          <thead><tr><th>Número de internación</th><th>Ingreso</th><th>Egreso</th><th>Estado</th></tr></thead>
          <tbody>{consulta.estado.datos.internaciones.map((internacion) => (
            <tr key={internacion.idInternacion}>
              <td>#{internacion.idInternacion}</td>
              <td><time dateTime={internacion.fechaInicio}>{internacion.fechaInicio.split("-").reverse().join("/")}</time></td>
              <td>{internacion.fechaFin ? <time dateTime={internacion.fechaFin}>{internacion.fechaFin.split("-").reverse().join("/")}</time> : "—"}</td>
              <td>{internacion.fechaFin === null ? "Abierta" : "Finalizada"}</td>
            </tr>
          ))}</tbody>
        </table></div>}
    </section>}
  </>;
}

export function ConsultaComentarios() {
  const consulta = useConsulta<ComentariosInternacion>();
  const [identificador, setIdentificador] = useState("");
  const [consultado, setConsultado] = useState("");
  function consultar(id: string, pagina = 1) {
    setConsultado(id);
    void consulta.consultar(`/api/internaciones/${encodeURIComponent(id)}/comentarios?pagina=${pagina}`);
  }
  return <>
    <section className="panel">
      <h2>Buscar internación</h2>
      <form className="query-form" onSubmit={(event) => { event.preventDefault(); consultar(identificador); }}>
        <div><label htmlFor="internacion">Número de internación</label><input id="internacion" type="number" min="0" max="2147483647" step="1" required value={identificador} onChange={(event) => setIdentificador(event.target.value)} /><p className="help">El número puede comenzar en cero.</p></div>
        <button disabled={consulta.estado.tipo === "cargando"}>Consultar comentarios</button>
      </form>
      <EstadoConsulta estado={consulta.estado} />
    </section>
    {consulta.estado.tipo === "datos" && <section className="panel" aria-labelledby="comentarios-title">
      <div className="panel-heading"><div><p className="eyebrow">Internación #{consulta.estado.datos.internacion.idInternacion}</p><h2 id="comentarios-title">{consulta.estado.datos.internacion.paciente.apellido}, {consulta.estado.datos.internacion.paciente.nombre}</h2><p>Médico principal: {consulta.estado.datos.internacion.medicoPrincipal ? `${consulta.estado.datos.internacion.medicoPrincipal.apellido}, ${consulta.estado.datos.internacion.medicoPrincipal.nombre}` : "Sin médico asignado"}</p></div></div>
      {consulta.estado.datos.comentarios.elementos.length === 0 ? <p className="notice">No hay comentarios en esta página de la internación.</p> : <div className="comments">
        {consulta.estado.datos.comentarios.elementos.map((comentario) => <article className="comment" key={comentario.idComentario}><p className="eyebrow">Recorrido #{comentario.idRecorrido}</p><h3>{comentario.medico.apellido}, {comentario.medico.nombre} <span className="muted">· Matrícula {comentario.medico.matricula}</span></h3><p className="muted">Fecha del recorrido: <time dateTime={`${comentario.fechaRecorrido}T${comentario.horaRecorrido}`}>{comentario.fechaRecorrido.split("-").reverse().join("/")} · {comentario.horaRecorrido}</time></p><p className="comment-text">{comentario.texto ?? "Comentario sin texto."}</p></article>)}
      </div>}
      <Paginador {...consulta.estado.datos.comentarios} cambiar={(pagina) => consultar(consultado, pagina)} />
    </section>}
  </>;
}

export function ConsultaMedico(){
  const consulta = useConsulta<Medico>();
  const [matricula, setMatricula] = useState("");

  function buscar(event: FormEvent<HTMLFormElement>){
    event.preventDefault();
    const params = new URLSearchParams({matricula});
    void consulta.consultar(`/api/medicos/particular?${params.toString()}`);
  }

  return <>
    <section className="panel" aria-labelledby="buscar-medico-title">
      <h2 id="buscar-medico-title">Buscar médico</h2>
      <form className="query-form" onSubmit={buscar}>
        <div>
          <label htmlFor="matricula-medico">Matrícula</label>
          <input
            id="matricula-medico"
            type="number"
            min={0}
            max={32767}
            step="1"
            required
            value={matricula}
            onChange={(event) => setMatricula(event.target.value)}
          />
          <p className="help">Ingresá el número de matrícula del médico.</p>
        </div>
        <button disabled={consulta.estado.tipo === "cargando"}>Consultar médico</button>
      </form>
      <EstadoConsulta estado={consulta.estado} />
    </section>
    {consulta.estado.tipo === "datos" && (
      <section className="panel" aria-labelledby="datos-medico-title">
        <div className="panel-heading">
          <div>
            <p className="eyebrow">
              Médico · Matrícula #{consulta.estado.datos.matricula} · {consulta.estado.datos.documento.tipoDoc} {consulta.estado.datos.documento.nroDoc}
            </p>
            <h2 id="datos-medico-title">
              {consulta.estado.datos.apellido}, {consulta.estado.datos.nombre}
            </h2>
          </div>
        </div>
        <dl className="patient-details">
          <div>
            <dt>Fecha de ingreso</dt>
            <dd>
              <time dateTime={consulta.estado.datos.fechaIngreso}>
                {consulta.estado.datos.fechaIngreso.split("-").reverse().join("/")}
              </time>
            </dd>
          </div>
          <div>
            <dt>Máximo de guardias</dt>
            <dd>{consulta.estado.datos.maxGuardias ?? "Sin límite especificado"}</dd>
          </div>
        </dl>
      </section>
    )}
  </>;
}
