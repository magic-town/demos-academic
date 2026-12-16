#!/usr/bin/env bash
# Ejecuta una receta de ffmpeg y deja una animación WebP en bucle lista para la página.
# Uso: bash scripts/imagen-ffmpeg.sh sitios/<slug> recetas/<slug>/animacion-N.sh
#
# La receta es un script bash que recibe en la variable SALIDA la ruta de un .mp4
# temporal y debe escribir ahí la animación con ffmpeg (960x540, 3 a 6 s), usando
# solo filtros (color, gradients, geq, drawbox, drawtext, overlay, rotate, life,
# mandelbrot...). Para texto: fontfile=$FUENTE (DejaVu Sans Bold).
# Este script convierte a sitios/<slug>/img/animacion-N.webp (bucle, ≤ 12 fps,
# ≤ 600 KB) y saca el fotograma fijo animacion-N.png (botón de pausa).
# Códigos: 70 sin ffmpeg/libwebp, 71 receta fallida, 72 conversión fallida.
set -uo pipefail
dir="${1:-}"; receta="${2:-}"
[[ -d "$dir" && -f "$receta" ]] || { echo "Uso: bash scripts/imagen-ffmpeg.sh sitios/<slug> recetas/<slug>/animacion-N.sh"; exit 64; }
command -v ffmpeg >/dev/null 2>&1 || { echo "ERROR_FFMPEG: no encuentro ffmpeg"; exit 70; }
[[ "$(ffmpeg -hide_banner -encoders 2>/dev/null)" == *libwebp_anim* ]] || { echo "ERROR_FFMPEG: ffmpeg no tiene libwebp"; exit 70; }

nombre="$(basename "$receta" .sh)"
mkdir -p "$dir/img"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export SALIDA="$tmp/anim.mp4"
export FUENTE="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
[[ -f "$FUENTE" ]] || FUENTE="$(fc-match -f '%{file}' 'DejaVu Sans:bold' 2>/dev/null)"

if ! bash "$receta" > "$tmp/receta.log" 2>&1 || [[ ! -s "$SALIDA" ]]; then
  echo "ERROR_FFMPEG: la receta falló. Últimas líneas:"; tail -n 8 "$tmp/receta.log"; exit 71
fi

dur="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$SALIDA" 2>/dev/null)"
dur="${dur%.*}"; [[ -n "$dur" ]] || dur=0
(( dur >= 2 && dur <= 8 )) || echo "AVISO: la animación dura ${dur}s (lo ideal es de 3 a 6 s)"

webp="$dir/img/$nombre.webp"; png="$dir/img/$nombre.png"
kb=0
for q in 70 55 40 30; do
  ffmpeg -v error -y -i "$SALIDA" -vf "fps=12,scale=960:540:force_original_aspect_ratio=decrease,pad=960:540:(ow-iw)/2:(oh-ih)/2" \
    -c:v libwebp_anim -lossless 0 -q:v "$q" -compression_level 6 -loop 0 -an "$webp" || { echo "ERROR_FFMPEG: no pude crear el WebP"; exit 72; }
  kb=$(( $(stat -c %s "$webp") / 1024 ))
  (( kb <= 600 )) && break
done
mitad="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$SALIDA" | awk '{printf "%.2f", $1/2}')"
ffmpeg -v error -y -ss "$mitad" -i "$SALIDA" -frames:v 1 -vf "scale=960:540:force_original_aspect_ratio=decrease,pad=960:540:(ow-iw)/2:(oh-ih)/2" "$png" \
  || { echo "ERROR_FFMPEG: no pude crear el fotograma fijo"; exit 72; }
(( kb <= 600 )) || echo "AVISO: el WebP pesa ${kb}KB (más de 600 KB); simplifica la receta"
echo "OK img/$nombre.webp 960x540 ${kb}KB (fijo: img/$nombre.png)"
