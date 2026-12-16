# RECETA DE EJEMPLO para scripts/imagen-ffmpeg.sh (copiar a recetas/<slug>/animacion-N.sh y adaptarla).
# Variables que recibe: $SALIDA (mp4 a escribir) y $FUENTE (DejaVu Sans Bold). 960x540, 3 a 6 s.
# Idea: formas con color+geq (círculos con alfa), movimiento con overlay x/y en función de t, texto con drawtext.
# Planeta que orbita alrededor de un sol (ejemplo de receta)
ffmpeg -v error -y -f lavfi -i "color=c=0x0b0f2e:s=960x540:d=4:r=24" \
  -f lavfi -i "color=c=0xffd54a:s=80x80:d=4:r=24,format=rgba,geq=r='255':g='213':b='74':a='if(lt(hypot(X-40,Y-40),38),255,0)'" \
  -f lavfi -i "color=c=0x4de8ff:s=30x30:d=4:r=24,format=rgba,geq=r='77':g='232':b='255':a='if(lt(hypot(X-15,Y-15),14),255,0)'" \
  -filter_complex "[0][1]overlay=440:230[a];[a][2]overlay=x='465+220*cos(2*PI*t/4)':y='255+110*sin(2*PI*t/4)',drawtext=fontfile=$FUENTE:text='Órbita':fontcolor=white:fontsize=40:x=30:y=30" \
  -t 4 -pix_fmt yuv420p "$SALIDA"
