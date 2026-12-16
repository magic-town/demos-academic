#!/usr/bin/env bash
# Comprueba que la página respeta el plan de láminas (ver scripts/reparto-pantallas.sh).
# Uso: bash scripts/comprobar-laminas.sh sitios/<slug> [N]
#   Con N (las «pantallas» pedidas) comprueba además que haya exactamente N láminas de contenido.
# Salida: "OK_LAMINAS contenido=… total=… formatos=…" (código 0)
#      o  "ERROR_LAMINAS" + una línea por problema (código 34).
set -uo pipefail
carpeta="${1:-}"; n="${2:-}"
html="$carpeta/index.html"
[[ -f "$html" ]] || { echo "Uso: bash scripts/comprobar-laminas.sh sitios/<slug> [N]"; exit 64; }
command -v node >/dev/null 2>&1 || { echo "ERROR: falta Node.js"; exit 10; }

node - "$html" "$n" <<'JS'
const fs = require("fs");
const [html, nTxt] = process.argv.slice(2);
const s = fs.readFileSync(html, "utf8").replace(/<!--[\s\S]*?-->/g, "");
const trozos = s.split(/<section\b/).slice(1);
const secciones = trozos
  .map(t => { const m = t.match(/^[^>]*\bclass="slide\b([^"]*)"[^>]*>/); return m ? { clases: m[1].trim().split(/\s+/), tag: m[0], cuerpo: t } : null; })
  .filter(Boolean);
const problemas = [];
const es = (x, c) => x.clases.includes(c);
const laminas = secciones.filter(x => es(x, "lamina"));
const formatos = laminas.map(x => (x.tag.match(/data-formato="([^"]*)"/) || [, "?"])[1]);
const CATALOGO = ["diagrama", "animacion", "giratorias", "app", "estatica", "interactiva", "datos", "paneles", "cofres", "glosario", "linea-tiempo", "resumen"];
const total = secciones.length, c = laminas.length;

if (nTxt && c !== Number(nTxt)) problemas.push(`hay ${c} láminas de contenido y se pidieron ${nTxt}`);
if (total !== c + 4) problemas.push(`hay ${total} láminas en total; deben ser ${c + 4} (portada + ${c} de contenido + quiz + juego + contraportada)`);
if (!total || !es(secciones[0], "portada")) problemas.push("la primera lámina debe ser la portada");
if (!total || !es(secciones[total - 1], "contraportada")) problemas.push("la última lámina debe ser la contraportada");
if (laminas.some((x, i) => secciones[i + 1] !== x)) problemas.push("las láminas de contenido deben ir seguidas, justo después de la portada");
const fijas = secciones.slice(1 + c, total - 1);
if (fijas.length !== 2 || !/id="quiz"/.test(fijas[0].cuerpo) || !/id="juego"/.test(fijas[1].cuerpo))
  problemas.push("después de las láminas de contenido deben ir, en orden, el quiz y el juego");

const cuenta = {};
formatos.forEach(f => cuenta[f] = (cuenta[f] || 0) + 1);
formatos.forEach(f => { if (!CATALOGO.includes(f)) problemas.push(`formato desconocido: ${f}`); });
if ((cuenta.diagrama || 0) !== 1) problemas.push(`debe haber exactamente 1 lámina «diagrama» (hay ${cuenta.diagrama || 0})`);
if (!cuenta.animacion) problemas.push("falta la lámina «animacion» (dibujo animado con ffmpeg)");
for (const [f, k] of Object.entries(cuenta)) {
  if (k > 2) problemas.push(`«${f}» aparece ${k} veces (máximo 2)`);
  if (["cofres", "glosario"].includes(f) && k > 1) problemas.push(`«${f}» solo puede aparecer una vez`);
}
formatos.forEach((f, i) => { if (i && f === formatos[i - 1]) problemas.push(`las láminas ${i} y ${i + 1} repiten el formato «${f}» seguidas`); });

const juego = (s.match(/id="juego"[^>]*data-juego="([^"]*)"/) || s.match(/data-juego="([^"]*)"[^>]*id="juego"/) || [, ""])[1];
if (!["memorama", "parejas", "propio"].includes(juego)) problemas.push(`data-juego debe ser memorama, parejas o propio (es «${juego}»)`);
const parejas = (s.match(/^const PAREJAS = \[([\s\S]*?)^\];/m) || [, ""])[1];
const nPar = (parejas.match(/\[\s*"/g) || []).length;
if (juego !== "propio" && nPar < 5) problemas.push(`el juego «${juego}» necesita 5 o 6 parejas en PAREJAS (hay ${nPar})`);
if (juego === "propio" && !/juegoTerminado\(/.test(s.split("CONTENIDO:INICIO extras-js")[1] || ""))
  problemas.push("el juego «propio» debe llamar a window.juegoTerminado('…') al terminar");

if (problemas.length) { console.log("ERROR_LAMINAS"); problemas.forEach(p => console.log(" - " + p)); process.exit(34); }
console.log(`OK_LAMINAS contenido=${c} total=${total} formatos=${formatos.join(",")}`);
JS
