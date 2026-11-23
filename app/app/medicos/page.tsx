import { ConsultaMedico } from "@/components/queries";

export default function Medicos() {
    return <>
        <header className="page-heading">
            <p className="eyebrow">Médicos</p>
            <h1>Consultar médico</h1>
            <p>Buscá los datos de un médico por número de matrícula.</p>
        </header>
        <ConsultaMedico />
    </>;
}