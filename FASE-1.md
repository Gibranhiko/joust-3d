# Eggbound · Isla Corona

Con Node y las dependencias instaladas, usa `npm run dev`. La ruta principal abre la arena y `/classic.html` conserva el prototipo anterior. Para generar el juego sin servidor ejecuta `node portable.mjs` y abre Eggbound.html en Chrome o Edge con WebGL 2.

## Partida

En cinco minutos compites con siete bots. Derriba al rival al descender sobre su casco. Los roces laterales hacen que ambos reboten. Derribar da 10 puntos, o 20 si el rival lleva la corona. Cualquier jinete puede recoger el huevo por 5 puntos y sustituir su poder. Al reaparecer pierdes la habilidad y conservas los puntos.

- WASD para moverte. Ratón para dirigir la vista, Q y E para girar. Si el cursor queda libre, haz clic en el juego.
- Mantén espacio para subir. Suelta para planear. Aterriza en tierra o plataformas para recuperar energía. Las plataformas son sólidas. Rodea los bordes para subir.
- Mantén Shift para picar y suelta para planear. El aro verde indica alineación horizontal dentro de 2.8 m. La cámara se inclina al picar y cede al movimiento manual. A mayor altura, mayor consumo de energía.
- F o X activa el poder. Tornado tarda 4 s en recargar, Meteorito 3 s y Dash 2.5 s. El anillo indica la recarga. El poder permanece equipado hasta morir o cambiarlo. Si recoges otro huevo durante la acción, el último recogido se equipa al terminar. Un huevo igual restaura la carga. Tornado recupera menos energía a gran altura y te eleva. Meteorito se usa en el aire y al aterrizar derriba hasta 3 m y empuja hasta 6 m. Dash acelera en la dirección del movimiento.
- Mantén Tab o View para ver la clasificación. P pausa. Enter inicia o continúa.

Con un mando Xbox, pulsa A para empezar. Palanca izquierda para moverte y derecha para la vista. R3 centra la cámara. RT o A para subir, LT o B para picar, X para activar tu poder y Start para pausar o continuar. Si desconectas el mando, se pausa la partida.

La arena usa Three.js y colisiones simples para el vuelo. Los árboles son decorativos. Los tres modelos de Blender están en src/riders.glb. El prototipo clásico mantiene Rapier y sus controles originales.



## Versión 1.3

Pulsa A o espacio para aletear hasta cinco veces por segundo. Mantén para el ritmo automático o utiliza RT para controlar la intensidad. Los huevos expulsados al derrotar a un rival rebotan y se pueden recoger después de 0.49 s. La pausa de impacto y la cámara lenta solo se activan en eliminaciones del jugador.

En el menú inicial y en pausa puedes ajustar la música, los efectos y la vibración. Si empiezas con mando y el navegador bloquea el audio, haz clic en el juego. La vibración requiere compatibilidad con dual-rumble.

La música se genera con `node score.mjs Floating-Feathers.wav`. Para actualizar la pista del juego convierte el WAV a MP3 de 128 kb/s en `src/feathers.mp3` y vuelve a ejecutar `node portable.mjs`.

## Versión 1.4

Alba es el búho marfil con bufanda coral. Camina con WASD o la palanca izquierda y mantén Shift o RB para correr. Aletea a velocidad de carrera para ganar impulso. Si despegas manteniendo Shift, suelta y vuelve a pulsar para picar.

Cada derribo en el aire antes de aterrizar suma medio punto al multiplicador, desde ×1 hasta ×3. Los huevos siempre valen 5 puntos. El combo se pierde al aterrizar o caer derrotado. En la pausa, pulsa R o Y para reiniciar de cero. Al terminar, Enter o A comienza otra partida y Escape o B vuelve al menú. Las estadísticas son de la ronda actual.

## Versión 1.5

El contacto se comprueba durante la caída a una velocidad mínima de 3 m/s. El margen lateral es 1.45 m, o 1.85 m en picada, para todos los jinetes. Después de un choque lateral la pareja tiene 0.35 s de protección mutua. Meteorito marca en rojo el área de derribo y en naranja la de empuje.

Los huevos salen a 15–18 m/s y pueden atraparse tras 0.39 s. Si te derriban, usa la palanca izquierda o WASD para desviar tu huevo hasta 1.45 s. Los bots también lo intentan. El huevo sigue disponible después y reapareces a los 2.4 s aunque lo atrapen antes.

## Versión 1.6

La arena mide 225 m de diámetro. Las 70 plumas doradas dan 2 puntos y vuelven a aparecer tras 36 s. Los 10 cristales valen 8 y tardan 57 s. El minimapa marca las plumas, los cristales cercanos y el lago de las cascadas. La pantalla final separa los puntos de exploración de los de combate y huevos.

## Versión 1.7 · ¡Modo huevo!

Al caer derrotado sales disparado a 21–25 m/s. La música se acelera un 12 %. Al tocar tierra tienes cinco segundos para escapar, incluidos los primeros 1.5 s de protección. Apunta con WASD o la palanca izquierda y pulsa Espacio o A una vez por brinco. Mantener el botón no repite el salto. Usa el ratón o la palanca derecha para mirar alrededor.

Si resistes, rompes el cascarón, sumas 5 puntos y vuelves al combate en el sitio del escape. Si te atrapan, el rival absorbe tu poder y reapareces en otra zona. La pantalla final incluye escapes y capturas de huevos controlados.

## Versión 1.8 · Transformación

La compresión del jinete y la nube de humo usan el tiempo visual para que la cámara lenta no prolongue la superposición. El cambio al huevo se produce a los 100 ms. La gota azul reacciona al salto y a rivales a menos de seis metros. Solo los huevos ajenos muestran el distintivo de poder. La música acelera a 1.40× al transformarte y a 1.55× en los dos últimos segundos de escape, y recupera su ritmo al salir.
