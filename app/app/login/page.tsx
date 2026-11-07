"use client";

import { useState, type FormEvent } from "react";

// Solo se aceptan rutas internas, para evitar redirecciones a otros sitios
function destinoSeguro(desde: string | null): string {
  if (!desde) return "/";
  if (!desde.startsWith("/") || desde.startsWith("//") || desde.startsWith("/\\")) {
    return "/";
  }
  return desde;
}

export default function LoginPage() {
  const [error, setError] = useState<string | null>(null);
  const [enviando, setEnviando] = useState(false);

  async function onSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setError(null);
    setEnviando(true);

    const datos = new FormData(e.currentTarget);
    try {
      const respuesta = await fetch("/api/auth", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          username: datos.get("username"),
          password: datos.get("password"),
        }),
      });

      if (!respuesta.ok) {
        const cuerpo = await respuesta.json().catch(() => null);
        setError(cuerpo?.error ?? "No se pudo iniciar sesión");
        return;
      }

      // Recarga completa para que el proxy vea la cookie nueva
      const desde = new URLSearchParams(window.location.search).get("desde");
      window.location.href = destinoSeguro(desde);
    } catch {
      setError("No se pudo conectar con el servidor");
    } finally {
      setEnviando(false);
    }
  }

  return (
    <main className="flex min-h-screen items-center justify-center bg-slate-100 px-4">
      <form
        onSubmit={onSubmit}
        className="w-full max-w-sm rounded-md border border-slate-300 bg-white p-8"
      >
        <h1 className="text-2xl font-semibold text-slate-900">
          Sistema de internaciones
        </h1>
        <p className="mt-1 text-sm text-slate-600">
          Ingresá con tu usuario para continuar.
        </p>

        <label
          htmlFor="username"
          className="mt-8 block text-sm font-medium text-slate-800"
        >
          Usuario
        </label>
        <input
          id="username"
          name="username"
          type="text"
          autoComplete="username"
          autoFocus
          required
          className="mt-1 w-full rounded border border-slate-400 px-3 py-2 text-slate-900 focus:border-teal-700 focus:outline-2 focus:outline-teal-700"
        />

        <label
          htmlFor="password"
          className="mt-5 block text-sm font-medium text-slate-800"
        >
          Contraseña
        </label>
        <input
          id="password"
          name="password"
          type="password"
          autoComplete="current-password"
          required
          className="mt-1 w-full rounded border border-slate-400 px-3 py-2 text-slate-900 focus:border-teal-700 focus:outline-2 focus:outline-teal-700"
        />

        {error && (
          <p role="alert" className="mt-5 text-sm text-red-700">
            {error}
          </p>
        )}

        <button
          type="submit"
          disabled={enviando}
          className="mt-8 w-full rounded bg-teal-800 px-4 py-2 font-medium text-white hover:bg-teal-900 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-teal-800 disabled:opacity-60"
        >
          {enviando ? "Ingresando..." : "Ingresar"}
        </button>
      </form>
    </main>
  );
}
