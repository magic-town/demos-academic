# 📚 Páginas educativas en un enlace

Escribe un tema y recibe una página educativa publicada en internet, con un
enlace listo para enviar por WhatsApp. La crea **OpenCode** siguiendo las reglas
de [`AGENTS.md`](AGENTS.md).

## 1. Lo que necesitas (una sola vez)

- **Node.js** (versión LTS): https://nodejs.org
- **OpenCode** instalado.
- Una cuenta de **surge** para publicar. En la terminal:
  ```
  npx surge login
  ```
  Pon tu correo y tu contraseña. Si aún no tienes cuenta, escribe `npx surge` y la crea.
- Para las animaciones y la miniatura: **ffmpeg** (con libwebp), **ImageMagick**
  y Google Chrome o Chromium.

## 2. Cómo crear una página

### Escribiendo el tema

1. Abre la terminal y escribe:
   ```
   cd ~/demos
   opencode
   ```
2. Escribe el tema y pulsa Enter, por ejemplo:
   ```
   Los volcanes
   ```
3. Si te pregunta para qué edad es, contesta (o no digas nada).
4. Al final recibes el enlace y una frase. Por ejemplo:
   ```
   https://los-volcanes-4821.surge.sh/
   Página sobre los volcanes para secundaria, nivel medio.
   ```
5. Copia el enlace y pégalo en WhatsApp. ¡Listo! 🎉
6. Para salir de OpenCode escribe `/exit`.

### Con el formulario (la forma más fácil) 🐱

1. Abre **Dolphin**, entra en la carpeta `demos` → `docs` y haz doble clic en
   **`formulario.html`**. Se abre en el navegador.
2. Elige el **tema**, la **materia**, el **nivel**, la **edad** y cuántas
   **láminas de contenido** quieres (tu página tendrá ese número + 4: portada,
   quiz, juego y contraportada). Pulsa **💾 ¡Guardar mi tarea!** y luego
   **👍 ¡Entendido, guardar!**.
   En la ventana que aparece, entra en la carpeta **demos › docs**, deja el
   nombre `formulario.json` y pulsa **Guardar** (si pregunta, **Reemplazar**).
   Así siempre hay un solo formulario: el último.
3. Abre la terminal y escribe:
   ```
   cd ~/demos
   opencode
   ```
4. Escribe solo esto y pulsa Enter:
   ```
   usa mi formulario
   ```
5. Al final recibes el enlace. Todos los enlaces quedan apuntados en
   `~/demos/lista_enlaces.txt`.

### Cómo es cada página

| Lámina | Qué tiene |
|---|---|
| Portada | El título, un dibujo de la materia y el botón **Comenzar**. |
| Contenido (las que elegiste) | Siempre **un dibujo animado** y **un diagrama** para tocar. Las demás cambian según el tema: tarjetas que giran, una app de celular, datos clave, paneles, cofres con secretos, glosario, línea de tiempo, lecturas o retos. Nunca dos iguales seguidas. |
| Quiz | 5 preguntas con rachas 🔥 y estrellas ⭐. |
| Juego | Un mini-juego para repasar: memorama, unir parejas u otro. |
| Contraportada | Tu nota del quiz, tu resultado del juego, tu medalla y una invitación a crear tu próximo demo. |

Cada materia tiene su propia portada: Ciencias naturales (sol y pasto),
Salud (coral y menta), Física (noche violeta), Matemáticas (gris y azul
marino), Ciencias sociales (arena y océano) e Historia (pergamino y burdeos).

## 3. Ideas de temas

Los volcanes · El Sistema Solar · El corazón · Las fracciones · Los mayas ·
La fotosíntesis · Los imanes · Los continentes · El antiguo Egipto · El ciclo del agua

## 4. Cambiar o quitar una página

Dentro de OpenCode puedes pedir, por ejemplo:

- «hazlo para primaria», «añade una línea de tiempo», «cambia los colores»:
  se cambia la misma página y el enlace sigue igual.
- «quita la página de los volcanes»: se borra de internet y de la carpeta.

## 5. Qué hay en esta carpeta

| Carpeta / archivo | Para qué sirve |
|---|---|
| `AGENTS.md` | Las reglas que sigue OpenCode. |
| `docs/formulario.html` | El formulario que abres con doble clic. |
| `plantilla/` | La base de cada página y de su miniatura. |
| `scripts/` | Los ayudantes: leer el formulario, plan de láminas, revisión, animaciones, miniatura y publicación. |
| `sitios/` | Una carpeta por cada página creada. |
| `recetas/` | Las recetas de las animaciones (no se publican). |
| `lista_enlaces.txt` | Todas las páginas publicadas. |

⚠️ Las páginas son públicas: **nunca pongas nombres, correos, teléfonos,
direcciones, colegio ni fotos**.
