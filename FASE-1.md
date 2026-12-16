# Eggbound · Isla Corona

Con Node y las dependencias instaladas, usa `npm run dev`. La ruta principal abre la arena y `/classic.html` conserva el prototipo anterior. Para generar el juego sin servidor ejecuta `node portable.mjs` y abre Eggbound.html en Chrome o Edge con WebGL 2.

## Partida

En cinco minutos compites con siete bots. Al chocar gana el jinete más alto. Si la diferencia es menor o igual a 0.7 m ambos se separan. Derribar da 10 puntos, o 20 si el rival lleva la corona. Cualquier jinete puede recoger el huevo por 5 puntos y sustituir su poder. Al reaparecer pierdes la habilidad y conservas los puntos.

- WASD para moverte. Ratón para dirigir la vista, Q y E para girar. Si el cursor queda libre, haz clic en el juego.
- Mantén espacio para subir. Suelta para planear. Aterriza en tierra o plataformas para recuperar energía. Las plataformas permiten subir desde abajo.
- Mantén Shift para picar y suelta para planear. El aro verde indica alineación horizontal dentro de 2.8 m. La cámara se inclina al picar y cede al movimiento manual. A mayor altura, mayor consumo de energía.
- F o X activa el poder. Tornado tarda 4 s en recargar, Meteorito 3 s y Dash 2.5 s. El anillo indica la recarga. El poder permanece equipado hasta morir o cambiarlo. Si recoges otro huevo durante la acción, el último recogido se equipa al terminar. Un huevo igual restaura la carga. Tornado recupera menos energía a gran altura y te eleva. Meteorito se usa en el aire y golpea en un radio de ocho metros al aterrizar. Dash acelera en la dirección del movimiento.
- Mantén Tab o View para ver la clasificación. P pausa. Enter inicia o continúa.

Con un mando Xbox, pulsa A para empezar. Palanca izquierda para moverte y derecha para la vista. R3 centra la cámara. RT o A para subir, LT o B para picar, X para activar tu poder y Start para pausar o continuar. Si desconectas el mando, se pausa la partida.

La arena usa Three.js y colisiones simples para el vuelo. Los árboles son decorativos. Los tres modelos de Blender están en src/riders.glb. El prototipo clásico mantiene Rapier y sus controles originales.


