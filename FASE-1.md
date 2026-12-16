# Eggbound · Isla Corona

Con Node y las dependencias instaladas, usa `npm run dev`. La ruta principal abre la arena y `/classic.html` conserva el prototipo anterior. Para generar el juego sin servidor ejecuta `node portable.mjs` y abre Eggbound.html en Chrome o Edge con WebGL 2.

## Partida

En cinco minutos compites con nueve bots. Al chocar gana el jinete más alto. Si la diferencia es menor o igual a 0.7 m ambos se separan. Derribar da 10 puntos, o 20 si el rival lleva la corona. Cualquier jinete puede recoger el huevo por 5 puntos y sustituir su poder. Al reaparecer pierdes la habilidad y conservas los puntos.

- WASD para moverte. Ratón para dirigir la vista, Q y E para girar. Si el cursor queda libre, haz clic en el juego.
- Mantén espacio para subir. Suelta para planear. Aterriza en tierra o plataformas para recuperar energía. Las plataformas permiten subir desde abajo.
- Shift inicia la picada. Espacio permite frenarla.
- F activa el poder con cuatro segundos de recarga. Tornado recupera energía y te eleva. Meteorito se usa en el aire y golpea en un radio de ocho metros al aterrizar. Dash acelera en la dirección del movimiento.
- P pausa. Enter inicia o continúa.

La arena usa Three.js y colisiones simples para el vuelo. Los árboles son decorativos. Los tres modelos de Blender están en src/riders.glb. El prototipo clásico mantiene Rapier y sus controles originales.
