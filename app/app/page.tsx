import Link from "next/link";

export default function Home() {
  return <>
    <header className="page-heading"><p className="eyebrow">Sistema de internaciones</p><h1>Información para el cuidado diario</h1><p>Consultá los pacientes, la disponibilidad de camas y los comentarios registrados durante los recorridos médicos.</p></header>
    <div className="module-grid">
      <Link className="module-card" href="/guardias"><span className="module-number">Equipo médico</span><h2>Guardias del mes</h2><p>Generá y consultá la planificación mensual por médico y especialidad.</p><span className="module-link">Planificar guardias →</span></Link>
      <Link className="module-card" href="/movimientos"><span className="module-number">Atención</span><h2>Movimientos de pacientes</h2><p>Ingresos con cama, traslados y egresos de internación.</p><span className="module-link">Registrar movimiento →</span></Link>
      <Link className="module-card" href="/pacientes"><span className="module-number">01 / Pacientes</span><h2>Consultar paciente</h2><p>Buscá los datos de un paciente por tipo y número de documento.</p><span className="module-link">Buscar paciente →</span></Link>
      <Link className="module-card" href="/habitaciones"><span className="module-number">02 / Infraestructura</span><h2>Camas disponibles</h2><p>Cantidad y detalle de camas libres en cada sector del hospital.</p><span className="module-link">Consultar disponibilidad →</span></Link>
      <Link className="module-card" href="/internaciones"><span className="module-number">03 / Seguimiento</span><h2>Comentarios de internación</h2><p>Fecha, médico y observaciones de los recorridos de una internación.</p><span className="module-link">Buscar internación →</span></Link>
      <Link className="module-card" href="/medicos"><span className="module-number">04 / Médicos </span><h2>Consultar médico </h2><p>Buscá los datos de un médico por número de matrícula.</p><span className="module-link"> Buscar médico →</span></Link>
      <Link className="module-card" href="/configuracion"><span className="module-number">05 / Configuración</span><h2>Conexión a SQL Server</h2><p>Guardá los datos de conexión y probá el acceso a tu base de datos.</p><span className="module-link">Configurar conexión →</span></Link>
    </div>
  </>;
}
