#!/usr/bin/env bash
# Crea la miniatura para WhatsApp/redes: sitios/<slug>/og-image.png (1200x630).
# Uso: bash scripts/og-image.sh sitios/<slug>
# Usa Chrome/Chromium headless con sitios/<slug>/og-image.html; si no hay navegador,
# hace una miniatura sencilla con ImageMagick usando el título de index.html.
# Falla si og-image.html conserva algún marcador {{...}}.
set -uo pipefail
carpeta="${1:-}"; carpeta="${carpeta%/}"
[[ -d "$carpeta" ]] || { echo "Uso: bash scripts/og-image.sh sitios/<slug>"; exit 64; }
command -v convert >/dev/null 2>&1 && command -v identify >/dev/null 2>&1 || { echo "ERROR: falta ImageMagick (convert/identify)"; exit 70; }
html="$carpeta/og-image.html"; png="$carpeta/og-image.png"
if [[ -f "$html" ]] && grep -q '{{' "$html"; then
  echo "ERROR: og-image.html conserva marcadores {{...}} sin rellenar"; exit 30
fi

chrome=""
for c in google-chrome google-chrome-stable chromium chromium-browser; do
  command -v "$c" >/dev/null 2>&1 && { chrome="$c"; break; }
done

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
if [[ -n "$chrome" && -f "$html" ]]; then
  ruta="$(cd "$carpeta" && pwd)/og-image.html"
  "$chrome" --headless=new --disable-gpu --no-first-run --hide-scrollbars --user-data-dir="$tmp/perfil" \
    --window-size=1200,630 --virtual-time-budget=1500 --screenshot="$tmp/og.png" "file://$ruta" >/dev/null 2>&1
fi
if [[ -s "$tmp/og.png" ]]; then
  convert "$tmp/og.png" -resize '1200x630!' -strip "$png"
else
  titulo="$(grep -oE 'property="og:title" content="[^"]*"' "$carpeta/index.html" 2>/dev/null | head -1 | sed -E 's/.*content="([^"]*)"/\1/')"
  fuente="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
  [[ -f "$fuente" ]] || fuente="$(fc-match -f '%{file}' 'DejaVu Sans:bold' 2>/dev/null)"
  convert -size 1200x630 gradient:'#1b1f3b-#4b3b8f' \
    \( -size 1040x400 -background none -fill white -font "$fuente" -gravity center caption:"${titulo:-Página educativa}" \) \
    -gravity center -composite -strip "$png" || { echo "ERROR: no pude crear la miniatura"; exit 71; }
fi
medida="$(identify -format '%wx%h' "$png" 2>/dev/null)"
kb=$(( $(stat -c %s "$png") / 1024 ))
[[ "$medida" == "1200x630" ]] || { echo "ERROR: la miniatura mide $medida (debe ser 1200x630)"; exit 72; }
echo "OK og-image.png $medida ${kb}KB"
