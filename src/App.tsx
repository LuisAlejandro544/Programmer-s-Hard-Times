/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

/**
 * Componente raíz de la interfaz web.
 * Muestra únicamente un "Hello World" minimalista y accesible para el entorno web.
 */
export default function App() {
  return (
    <main className="min-h-screen w-full bg-slate-950 text-slate-100 flex items-center justify-center px-6">
      <section
        aria-labelledby="hello-heading"
        className="max-w-md w-full rounded-2xl border border-slate-800 bg-slate-900/70 p-8 text-center shadow-xl"
      >
        <h1
          id="hello-heading"
          className="text-4xl font-semibold tracking-tight text-white"
        >
          Hello, World!
        </h1>
        <p className="mt-3 text-sm text-slate-400">
          Entorno web listo.
        </p>
      </section>
    </main>
  );
}
