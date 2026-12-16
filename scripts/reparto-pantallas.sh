#!/usr/bin/env bash
# Plan de láminas de la página.
# Uso: bash scripts/reparto-pantallas.sh <N>     (N = «pantallas» del formulario, de 2 a 12; sin formulario: 3)
#
# N es el número de LÁMINAS DE CONTENIDO. La página tiene SIEMPRE N + 4 láminas:
#   portada + N de contenido + quiz + juego + contraportada.
# De las N de contenido:
#   · exactamente 1 «diagrama» (diagrama académico detallado, SVG interactivo),
#   · al menos 1 «animacion» (dibujo animado con ffmpeg; máximo 2),
#   · el resto lo elige el agente del catálogo según el subtema.
# Reglas: ningún formato más de 2 veces; dos láminas seguidas nunca repiten formato;
#         «diagrama», «cofres» y «glosario» solo una vez.
# Salida: el plan y al final una línea
#   "LAMINAS contenido=N total=N+4 diagrama=1 animacion=1-2 a_elegir=N-2"
set -euo pipefail
n="${1:-}"
[[ "$n" =~ ^[0-9]+$ ]] && (( n >= 2 && n <= 12 )) || { echo "Uso: bash scripts/reparto-pantallas.sh <N de 2 a 12>"; exit 64; }

total=$(( n + 4 )); elegir=$(( n - 2 ))
maxanim=1; (( n >= 5 )) && maxanim=2
echo "La página tendrá $total láminas en este orden:"
printf '  %-8s %s\n' "1" "portada"
if (( n == 2 )); then
  printf '  %-8s %s\n' "2-3" "contenido: 1 diagrama + 1 animacion (en el orden que mejor cuente el tema, sin otras)"
else
  printf '  %-8s %s\n' "2-$(( n + 1 ))" "contenido ($n láminas): 1 diagrama + 1 animacion + $elegir a elegir"
fi
printf '  %-8s %s\n' "$(( n + 2 ))" "quiz (5 preguntas)"
printf '  %-8s %s\n' "$(( n + 3 ))" "juego (memorama, parejas o propio; no otro quiz)"
printf '  %-8s %s\n' "$(( n + 4 ))" "contraportada (resultados, felicitaciones, invitación)"
if (( elegir > 0 )); then
  echo "Catálogo para las $elegir a elegir: giratorias, app, estatica, interactiva, datos, paneles, cofres, glosario, linea-tiempo, resumen"
  (( maxanim == 2 )) && echo "  (también puedes usar una 2.ª animacion)"
  echo "Reglas: ningún formato más de 2 veces · nunca dos seguidas con el mismo formato · diagrama, cofres y glosario solo 1 vez."
fi
echo "LAMINAS contenido=$n total=$total diagrama=1 animacion=1-$maxanim a_elegir=$elegir"
