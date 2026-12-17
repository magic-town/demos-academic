# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Las reglas completas del flujo (tema → página publicada en surge.sh) están en
`AGENTS.md`, escrito para OpenCode pero válido igual aquí. Síguelas al pie de
la letra, incluida la respuesta final de solo dos líneas y hablarle a la
usuaria en español, con frases cortas y sin explicar código:

@AGENTS.md

## Comandos (desde la raíz del repo)

No hay build, lint ni tests: es HTML/CSS/JS estático y los scripts bash son la
única automatización. Lo más cercano a «tests» son estas comprobaciones:

```bash
bash scripts/reparto-pantallas.sh <N>                       # plan de N+4 láminas
bash scripts/comprobar-laminas.sh sitios/<slug> <N>         # valida el plan (OK_LAMINAS / código 34)
bash scripts/imagen-ffmpeg.sh sitios/<slug> recetas/<slug>/animacion-1.sh
bash scripts/og-image.sh sitios/<slug>                      # og-image.png 1200x630
grep -c '{{' sitios/<slug>/index.html                       # debe dar 0
bash scripts/publicar.sh sitios/<slug> <dominio> [--formulario]
```

## Arquitectura en grande

- **Una plantilla, muchas copias.** `plantilla/index.base.html` (~1400 líneas)
  es la página entera: CSS de los 6 diseños (`html[data-diseno="..."]`), un
  ejemplo de cada formato de lámina y el motor JS. Cada tema es una copia en
  `sitios/<slug>/index.html` donde solo se tocan los marcadores `{{...}}` y los
  bloques `CONTENIDO:INICIO x … CONTENIDO:FIN x`. Nunca se edita `plantilla/`.
- **Datos separados del motor.** El primer `<script>` empieza con los bloques
  de datos (`DIAGRAMA`, `CURIOSIDADES`, `QUIZ`, `PAREJAS`); el resto es el
  motor (estrellas, rangos, logros, quiz, juego, medalla), que se activa según
  lo que encuentre en el DOM (`HAY`) y guarda el progreso en `localStorage`
  con clave por host. El último `<script>` es `extras-js` para JS propio.
- **El contrato de las láminas lo impone un script, no solo el texto.**
  `comprobar-laminas.sh` parsea el HTML con Node (`<section class="slide …">`,
  `data-formato`, `id="quiz"`, `id="juego"` + `data-juego`, `const PAREJAS`).
  Si cambias esa estructura, el chequeo y `publicar.sh` fallarán.
- **Imágenes generadas, nunca descargadas.** Recetas ffmpeg en
  `recetas/<slug>/` (no se publican) → `sitios/<slug>/img/animacion-N.webp`
  (+ `.png` fijo). La miniatura sale de `sitios/<slug>/og-image.html`.
- **`publicar.sh` es la puerta final:** repite todas las comprobaciones,
  escribe `CNAME`, publica con `npx surge`, verifica con curl y añade la línea
  a `lista_enlaces.txt`. El `CNAME` es la fuente del dominio para cambios.
- **Formulario:** `docs/formulario.html` (lo abre la usuaria) guarda
  `formulario.json`; `leer-formulario.sh` lo busca, lo valida y lo deja como
  único `docs/formulario.json` (ignorado por git, contiene datos de la usuaria).

## Notas

- El README dice `cd ~/demos` y `opencode`; el repo real está en
  `/home/sonia/demo`. No cambies el README salvo que te lo pidan.
