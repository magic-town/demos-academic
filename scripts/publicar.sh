#!/usr/bin/env bash
# Publica una carpeta en surge.sh y comprueba que funciona.
# Uso: bash scripts/publicar.sh sitios/<slug> <slug>-1234.surge.sh [--formulario]
# Publica index.html, og-image.png y la carpeta img/ (animaciones hechas con scripts/imagen-ffmpeg.sh).
#   --formulario: la página se hizo con docs/formulario.json; sus datos
#                 (diseño, nivel, edad, láminas) se anotan en lista_enlaces.txt
#                 y se comprueba que tenga las láminas pedidas.
# Al terminar bien, añade una línea a lista_enlaces.txt (raíz del repo).
# Códigos: 10 sin Node, 20 sesión, 30 marcadores, 31/32 og:image, 33 imágenes,
#          34 láminas, 40 dominio ocupado, 50 surge falló, 60/61/62 verificación.
set -uo pipefail

carpeta="${1:-}"; dominio="${2:-}"; opcion="${3:-}"
raiz="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -z "$carpeta" || -z "$dominio" ]]; then
  echo "Uso: bash scripts/publicar.sh sitios/<tema> <tema>-1234.surge.sh [--formulario]"; exit 64
fi
carpeta="${carpeta%/}"
dominio="${dominio#https://}"; dominio="${dominio#http://}"; dominio="${dominio%/}"
[[ "$dominio" == *.surge.sh ]] || { echo "ERROR: el dominio debe terminar en .surge.sh (recibí: $dominio)"; exit 64; }
[[ -f "$carpeta/index.html" ]] || { echo "ERROR: no existe $carpeta/index.html"; exit 66; }
url="https://$dominio/"

# 1) Node.js
if ! command -v node >/dev/null 2>&1 || ! command -v npx >/dev/null 2>&1; then
  echo "ERROR: falta Node.js (no encuentro 'node' ni 'npx')."
  echo "Instálalo desde https://nodejs.org (versión LTS) y vuelve a intentarlo."
  exit 10
fi

# 2) Sesión de surge (evita que surge se quede esperando correo/contraseña)
if [[ -z "${SURGE_TOKEN:-}" ]] && ! grep -qs 'surge.surge.sh' "$HOME/.netrc"; then
  echo "ERROR_SESION: surge no tiene la sesión iniciada."
  echo "Escribe en la terminal (fuera de OpenCode):   npx surge login"
  echo "Pon tu correo y tu contraseña de surge. Si aún no tienes cuenta, escribe:   npx surge"
  exit 20
fi

# 3) Comprobaciones rápidas del sitio
if grep -q '{{' "$carpeta/index.html"; then
  echo "ERROR: quedan marcadores {{...}} sin rellenar en $carpeta/index.html"; exit 30
fi
if ! grep -q "property=\"og:image\" content=\"https://$dominio/og-image.png\"" "$carpeta/index.html"; then
  echo "ERROR: index.html no usa https://$dominio/ en las etiquetas og:image"; exit 31
fi
[[ -f "$carpeta/og-image.png" ]] || { echo "ERROR: falta $carpeta/og-image.png (genera con: bash scripts/og-image.sh $carpeta)"; exit 32; }
# Estructura: portada + N láminas de contenido + quiz + juego + contraportada
n_pedidas=""
if [[ "$opcion" == "--formulario" && -f "$raiz/docs/formulario.json" ]]; then
  n_pedidas="$(node -e 'try{const d=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));if(Number.isInteger(d.pantallas))console.log(d.pantallas)}catch(_){}' "$raiz/docs/formulario.json" 2>/dev/null)"
fi
bash "$raiz/scripts/comprobar-laminas.sh" "$carpeta" $n_pedidas || exit 34
faltan=""
while read -r ruta; do
  [[ -n "$ruta" && ! -f "$carpeta/$ruta" ]] && faltan+=" $ruta"
done < <(grep -oE '(src|data-fijo)="img/[^"]+"' "$carpeta/index.html" | sed -E 's/.*="([^"]+)"/\1/' | sort -u)
if [[ -n "$faltan" ]]; then
  echo "ERROR_IMAGENES: index.html usa imágenes que no existen:$faltan"
  echo "Genera cada una con: bash scripts/imagen-ffmpeg.sh $carpeta recetas/<slug>/animacion-N.sh"
  exit 33
fi
echo "$dominio" > "$carpeta/CNAME"

# 4) Publicar (solo index.html, og-image.png, img/ y CNAME)
pub="$(mktemp -d)"; trap 'rm -rf "$pub"' EXIT
cp "$carpeta/index.html" "$carpeta/og-image.png" "$carpeta/CNAME" "$pub/"
[[ -d "$carpeta/img" ]] && cp -r "$carpeta/img" "$pub/img"
echo "Publicando $carpeta en $url ..."
salida="$(npx --yes surge "$pub" "$dominio" < /dev/null 2>&1)"; codigo=$?
limpia="$(printf '%s' "$salida" | sed -E 's/\x1b\[[0-9;]*m//g')"
if printf '%s' "$limpia" | grep -qiE 'do not have permission|not have access|already (taken|in use)|is not available'; then
  echo "ERROR_DOMINIO_OCUPADO: $dominio ya es de otra persona. Elige otros 4 dígitos."; exit 40
fi
if printf '%s' "$limpia" | grep -qiE 'login|unauthorized|token'; then
  if (( codigo != 0 )); then
    echo "ERROR_SESION: surge pidió iniciar sesión otra vez."
    echo "Escribe en la terminal (fuera de OpenCode):   npx surge login"; exit 20
  fi
fi
if (( codigo != 0 )) || ! printf '%s' "$limpia" | grep -qi 'success'; then
  echo "ERROR: surge no pudo publicar. Últimas líneas:"; printf '%s\n' "$limpia" | tail -n 8; exit 50
fi

# 5) Verificar con curl (surge puede tardar unos segundos)
estado="000"
for i in 1 2 3 4 5 6; do
  estado="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 15 "$url" || echo 000)"
  [[ "$estado" == "200" ]] && break; sleep 3
done
echo "Página:   $url -> HTTP $estado"
[[ "$estado" == "200" ]] || { echo "ERROR: la página no responde bien"; exit 60; }
read -r og_estado og_tipo < <(curl -sS -o /dev/null -w '%{http_code} %{content_type}\n' --max-time 15 "${url}og-image.png" || echo "000 -")
echo "og:image: ${url}og-image.png -> HTTP $og_estado ($og_tipo)"
[[ "$og_estado" == "200" && "$og_tipo" == image/png* ]] || { echo "ERROR: la og:image no carga como image/png"; exit 61; }
img="$(grep -oE 'src="img/[^"]+"' "$carpeta/index.html" | head -1 | sed -E 's/src="([^"]+)"/\1/')"
if [[ -n "$img" ]]; then
  read -r img_estado img_tipo < <(curl -sS -o /dev/null -w '%{http_code} %{content_type}\n' --max-time 15 "$url$img" || echo "000 -")
  echo "Imagen:   $url$img -> HTTP $img_estado ($img_tipo)"
  [[ "$img_estado" == "200" && "$img_tipo" == image/* ]] || { echo "ERROR: las imágenes de img/ no cargan bien"; exit 62; }
fi

# 6) Anotar en lista_enlaces.txt (una línea por publicación)
lista="$raiz/lista_enlaces.txt"
[[ -f "$lista" ]] || echo "# Páginas publicadas: fecha | título | diseño | nivel | edad | láminas | enlace" > "$lista"
titulo="$(grep -oE 'property="og:title" content="[^"]*"' "$carpeta/index.html" | head -1 | sed -E 's/.*content="([^"]*)"/\1/')"
diseno="—"; nivel="—"; edad="—"; laminas="—"
if [[ "$opcion" == "--formulario" && -f "$raiz/docs/formulario.json" ]]; then
  IFS=$'\t' read -r diseno nivel edad laminas < <(node -e '
    const d = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
    console.log([d.diseno_nombre || "—", d.nivel || "—", d.edad ? d.edad + " años" : "—", d.pantallas ? (d.pantallas + 4) + " láminas" : "—"].join("\t"));
  ' "$raiz/docs/formulario.json" 2>/dev/null || printf '—\t—\t—\t—\n')
else
  total="$(grep -c '<section class="slide' "$carpeta/index.html")"
  [[ "$total" =~ ^[0-9]+$ ]] && laminas="$total láminas"
fi
nota=""
grep -qsF "$url" "$lista" && nota=" (actualización)"
printf '%s | %s | %s | %s | %s | %s | %s%s\n' "$(date '+%Y-%m-%d %H:%M')" "${titulo:-$dominio}" "$diseno" "$nivel" "$edad" "$laminas" "$url" "$nota" >> "$lista"

echo "OK $url"
