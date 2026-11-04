"use client";

import { useEffect, useState } from "react";
import type { ConexionEditable, ConexionPublica, ResultadoConexion } from "@/lib/connection/contracts";

const inicial: ConexionEditable = {
  servidor: "localhost", puerto: "", baseDatos: "Hospital", autenticacion: "sql", usuario: "", contrasena: "", cifrar: true, confiarCertificado: false,
};

function editar(config: ConexionPublica): ConexionEditable {
  return { servidor: config.servidor, puerto: config.puerto === null ? "" : String(config.puerto), baseDatos: config.baseDatos, autenticacion: config.autenticacion, usuario: config.usuario, contrasena: "", cifrar: config.cifrar, confiarCertificado: config.confiarCertificado };
}

export function ConfiguracionConexion() {
  const [datos, setDatos] = useState<ConexionEditable>(inicial);
  const [tieneContrasena, setTieneContrasena] = useState(false);
  const [cargando, setCargando] = useState(true);
  const [accion, setAccion] = useState<"guardar" | "probar" | null>(null);
  const [mensaje, setMensaje] = useState<{ error: boolean; texto: string } | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    async function cargar() {
      try {
        const response = await fetch("/api/configuracion/conexion", { cache: "no-store", signal: controller.signal });
        const resultado: ResultadoConexion = await response.json();
        if (!resultado.ok) throw new Error(resultado.error.mensaje);
        if (resultado.datos.configuracion) {
          setDatos(editar(resultado.datos.configuracion));
          setTieneContrasena(resultado.datos.configuracion.tieneContrasena);
        }
      } catch (error) {
        if (!controller.signal.aborted) setMensaje({ error: true, texto: error instanceof Error ? error.message : "No se pudo cargar la configuración." });
      } finally {
        if (!controller.signal.aborted) setCargando(false);
      }
    }
    void cargar();
    return () => controller.abort();
  }, []);

  function cambiar<K extends keyof ConexionEditable>(campo: K, valor: ConexionEditable[K]) {
    setDatos((actual) => ({ ...actual, [campo]: valor }));
    setMensaje(null);
  }

  async function enviar(tipo: "guardar" | "probar") {
    setAccion(tipo);
    setMensaje(null);
    try {
      const response = await fetch(`/api/configuracion/conexion${tipo === "probar" ? "/probar" : ""}`, {
        method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(datos), cache: "no-store",
      });
      const resultado: ResultadoConexion = await response.json();
      if (!resultado.ok || !response.ok) throw new Error(resultado.ok ? "No se pudo completar la operación." : resultado.error.mensaje);
      if (tipo === "guardar" && resultado.datos.configuracion) {
        setDatos(editar(resultado.datos.configuracion));
        setTieneContrasena(resultado.datos.configuracion.tieneContrasena);
      }
      setMensaje({ error: false, texto: resultado.datos.mensaje ?? "Operación completada." });
    } catch (error) {
      setMensaje({ error: true, texto: error instanceof Error ? error.message : "No se pudo contactar con el servidor." });
    } finally { setAccion(null); }
  }

  return <section className="panel" aria-labelledby="conexion-title">
    <h2 id="conexion-title">Datos de SQL Server</h2>
    <p className="muted">La configuración se guarda en este servidor. La contraseña guardada no se devuelve al navegador.</p>
    {cargando && <p role="status" className="notice">Cargando configuración…</p>}
    <form className="connection-form" onSubmit={(event) => { event.preventDefault(); void enviar("guardar"); }}>
      <fieldset disabled={cargando || accion !== null}>
        <legend className="sr-only">Configuración de conexión</legend>
        <div className="connection-grid">
          <div><label htmlFor="servidor">Servidor o servidor\instancia</label><input id="servidor" name="servidor" required maxLength={253} autoComplete="off" placeholder="localhost o localhost\SQLEXPRESS" value={datos.servidor} onChange={(event) => cambiar("servidor", event.target.value)} /><p className="help">Usá el nombre que aparece en SQL Server Management Studio.</p></div>
          <div><label htmlFor="puerto">Puerto TCP (opcional)</label><input id="puerto" name="puerto" type="number" min="1" max="65535" placeholder="1433" value={datos.puerto} onChange={(event) => cambiar("puerto", event.target.value)} /><p className="help">Dejalo vacío si indicás una instancia. Sin instancia se usa 1433.</p></div>
          <div><label htmlFor="baseDatos">Base de datos</label><input id="baseDatos" name="baseDatos" required maxLength={128} autoComplete="off" value={datos.baseDatos} onChange={(event) => cambiar("baseDatos", event.target.value)} /></div>
          <div><label htmlFor="autenticacion">Autenticación</label><select id="autenticacion" name="autenticacion" value={datos.autenticacion} onChange={(event) => cambiar("autenticacion", event.target.value as ConexionEditable["autenticacion"])}><option value="sql">Usuario de SQL Server</option><option value="windows">Windows integrada</option></select></div>
          {datos.autenticacion === "sql" && <>
            <div><label htmlFor="usuario">Usuario SQL Server</label><input id="usuario" name="usuario" required autoComplete="username" maxLength={128} value={datos.usuario} onChange={(event) => cambiar("usuario", event.target.value)} /></div>
            <div><label htmlFor="contrasena">Contraseña</label><input id="contrasena" name="contrasena" type="password" maxLength={512} autoComplete="new-password" value={datos.contrasena} placeholder={tieneContrasena ? "Contraseña guardada" : "Ingresá la contraseña"} onChange={(event) => cambiar("contrasena", event.target.value)} /><p className="help">{tieneContrasena ? "Vacía conserva la guardada para el mismo destino y usuario." : "La contraseña se envía únicamente al servidor para guardar o probar."}</p></div>
          </>}
        </div>
        {datos.autenticacion === "windows" && <p className="notice">Se usa la cuenta de Windows que ejecuta la aplicación. Requiere ODBC Driver 18 for SQL Server instalado en esa máquina.</p>}
        <div className="connection-options">
          <label className="check-label"><input type="checkbox" checked={datos.cifrar} onChange={(event) => cambiar("cifrar", event.target.checked)} />Cifrar la conexión</label>
          <label className="check-label"><input type="checkbox" checked={datos.confiarCertificado} onChange={(event) => cambiar("confiarCertificado", event.target.checked)} />Confiar en el certificado del servidor</label>
          <p className="help">Esta última opción permite usar un certificado autofirmado en tu entorno local.</p>
        </div>
        <div className="connection-actions"><button type="submit">{accion === "guardar" ? "Guardando…" : "Guardar configuración"}</button><button className="secondary" type="button" onClick={(event) => { if (event.currentTarget.form?.reportValidity()) void enviar("probar"); }}>{accion === "probar" ? "Probando conexión…" : "Probar conexión"}</button></div>
      </fieldset>
    </form>
    {accion === "probar" && <p role="status" className="notice">Comprobando acceso a SQL Server…</p>}
    {mensaje && <p role={mensaje.error ? "alert" : "status"} className={`notice ${mensaje.error ? "error" : "success"}`}>{mensaje.texto}</p>}
    <p className="help connection-footnote">Probar verifica el acceso sin modificar la base ni guardar el formulario. Las consultas de camas e internaciones se conectarán en un incremento posterior.</p>
  </section>;
}
