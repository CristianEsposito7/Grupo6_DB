import type { Metadata } from "next";
import Link from "next/link";
import "./globals.css";
import BotonLogout from "@/components/BotonLogout";

export const metadata: Metadata = {
  title: "Hospital · Sistema de internaciones",
  description: "Disponibilidad de camas y seguimiento de internaciones",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html
      lang="es"
      className="h-full antialiased"
    >
      <body className="min-h-full flex flex-col">
        <a className="skip-link" href="#contenido">Ir al contenido</a>
        <header className="site-header"><div className="header-inner"><Link className="brand" href="/"><span className="brand-symbol" aria-hidden="true">+</span><span>Hospital<small>Sistema de internaciones</small></span></Link><nav aria-label="Navegación principal"><Link href="/">Inicio</Link><Link href="/pacientes">Pacientes</Link><Link href="/guardias">Guardias</Link><Link href="/movimientos">Movimientos</Link><Link href="/habitaciones">Camas</Link><Link href="/internaciones">Internaciones</Link><Link href="/medicos">Médicos</Link><Link href="/configuracion">Configuración</Link><BotonLogout /></nav></div></header>
        <main id="contenido" className="workspace">{children}</main>
        <footer className="site-footer">Sistema de internaciones · Proyecto académico</footer>
      </body>
    </html>
  );
}
