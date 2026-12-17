#!/usr/bin/env bash
# Lee el formulario que la usuaria guardó con docs/formulario.html.
# Uso: bash scripts/leer-formulario.sh
# Toma el formulario*.json más reciente (docs/, Descargas, ~/demo, Escritorio y,
# si hace falta, la carpeta personal), lo deja como docs/formulario.json y borra
# las copias sobrantes de docs/ y Descargas: siempre hay un solo formulario.
# Salida: "FORMULARIO {json}" (código 0)
#      o  "ERROR_SIN_FORMULARIO" (código 2)
#      o  "ERROR_FORMULARIO_INVALIDO <motivo>" (código 3)
set -uo pipefail
raiz="$(cd "$(dirname "$0")/.." && pwd)"
docs="$raiz/docs"; mkdir -p "$docs"
command -v node >/dev/null 2>&1 || { echo "ERROR: falta Node.js"; exit 10; }

descargas=()
for d in "$HOME/Descargas" "$HOME/Downloads"; do [[ -d "$d" ]] && descargas+=("$d"); done
lugares=("$docs" "${descargas[@]}" "$HOME/demo" "$HOME/demos" "$HOME/Escritorio" "$HOME/Desktop")

buscar() {  # imprime "epoch ruta" de cada formulario*.json
  find "$@" -maxdepth "${PROF:-1}" -type f -iname 'formulario*.json' -printf '%T@ %p\n' 2>/dev/null
}
existentes=(); for l in "${lugares[@]}"; do [[ -d "$l" ]] && existentes+=("$l"); done
ultimo="$( (( ${#existentes[@]} )) && buscar "${existentes[@]}" | sort -rn | head -1 | cut -d' ' -f2-)"
if [[ -z "$ultimo" ]]; then
  ultimo="$(PROF=4 buscar "$HOME" | grep -v '/\.' | sort -rn | head -1 | cut -d' ' -f2-)"
fi
[[ -n "$ultimo" && -f "$ultimo" ]] || { echo "ERROR_SIN_FORMULARIO"; exit 2; }

destino="$docs/formulario.json"
tmp="$(mktemp)"; cp "$ultimo" "$tmp"
# Un solo formulario: borra las copias de docs/ y Descargas
for l in "$docs" "${descargas[@]}"; do
  find "$l" -maxdepth 1 -type f -iname 'formulario*.json' -delete 2>/dev/null
done
mv "$tmp" "$destino"

node - "$destino" <<'JS'
const fs = require("fs");
const archivo = process.argv[2];
const mal = m => { console.log("ERROR_FORMULARIO_INVALIDO " + m); process.exit(3); };
let d;
try { d = JSON.parse(fs.readFileSync(archivo, "utf8")); } catch (_) { mal("el archivo no se puede leer (guárdalo otra vez desde el formulario)"); }
if (!d || d.tipo !== "formulario-plantilla") mal("no es un formulario de esta carpeta");
const DIS = { biologia: "Biología", espanol: "Español", salud: "Ciencias de la Salud", fisica: "Física", matematicas: "Matemáticas", sociales: "Ciencias sociales", historia: "Historia" };
if (d.diseno === "naturales") d.diseno = "biologia";
const tema = String(d.tema || "").replace(/\s+/g, " ").trim();
if (!tema) mal("falta el tema");
if (tema.length > 80) mal("el tema es muy largo (máximo 80 letras)");
if (!DIS[d.diseno]) mal("falta elegir la materia (diseño)");
if (!["medio", "avanzado", "experto"].includes(d.nivel)) mal("falta elegir el nivel");
const edad = Number(d.edad), pant = Number(d.pantallas);
if (!Number.isInteger(edad) || edad < 8 || edad > 13) mal("la edad debe ser de 8 a 13 años");
if (!Number.isInteger(pant) || pant < 2 || pant > 12) mal("las láminas deben ser de 2 a 12");
const limpio = { tipo: d.tipo, version: 1, tema, diseno: d.diseno, diseno_nombre: DIS[d.diseno], nivel: d.nivel, edad, pantallas: pant, guardado: String(d.guardado || "") };
fs.writeFileSync(archivo, JSON.stringify(limpio, null, 2) + "\n");
console.log("FORMULARIO " + JSON.stringify(limpio));
JS
