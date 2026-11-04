import { ConfiguracionConexion } from "@/components/connection-settings";

export default function Configuracion() {
  return <><header className="page-heading"><p className="eyebrow">Configuración</p><h1>Conexión a la base de datos</h1><p>Configurá SQL Server y comprobá el acceso desde la máquina que ejecuta la aplicación.</p></header><ConfiguracionConexion /></>;
}
