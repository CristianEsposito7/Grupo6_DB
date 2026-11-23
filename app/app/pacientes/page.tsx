import { ConsultaPaciente } from "@/components/queries";
import { VistasPacientes } from "@/components/operaciones";

export default function Pacientes() {
  return <>
    <header className="page-heading">
      <p className="eyebrow">Pacientes</p>
      <h1>Consultar paciente</h1>
      <p>Buscá los datos de un paciente por tipo y número de documento.</p>
    </header>
    <ConsultaPaciente />
    <VistasPacientes />
  </>;
}
