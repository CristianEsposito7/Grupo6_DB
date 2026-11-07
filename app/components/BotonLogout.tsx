"use client";

export default function BotonLogout() {
  async function cerrarSesion() {
    await fetch("/api/auth", { method: "DELETE" });
    window.location.href = "/login";
  }

  return (
    <button
      type="button"
      onClick={cerrarSesion}
      className="rounded border border-slate-400 px-3 py-1 text-sm text-slate-800 hover:bg-slate-100"
    >
      Cerrar sesión
    </button>
  );
}
