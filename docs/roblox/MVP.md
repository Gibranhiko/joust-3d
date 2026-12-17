# Eggbound · Primer lugar local

## Flujo

Desde games/roblox, Rojo 7.8.0 genera Eggbound.rbxlx con [el proyecto](../../games/roblox/default.project.json). Para desarrollar en vivo, inicia `rojo serve` y conecta el plugin desde Studio en un lugar de pruebas. Reinicia Studio si ya estaba abierto al instalar el plugin. El archivo generado abre sin el plugin. Los scripts de este repo son la fuente de los cambios.

En Windows las herramientas locales están en `%LOCALAPPDATA%\EggboundTools`. Si la terminal se abrió antes de instalar, abre otra para actualizar el PATH. Luau CLI 0.750 permite comprobar las reglas sin publicar el lugar.

## Simulación

Match.server controla cuatro plazas. La entrada solicita dirección, aleteo, carrera, picada y uso de poder. El servidor valida la magnitud, limita la frecuencia y neutraliza controles antiguos. Ejecuta Simulation a 60 pasos por segundo y envía estados a 20 Hz. Play interpola posiciones y calcula la cámara local. Evaluar la latencia antes de añadir predicción.

El contacto compara la posición al cruzar 2.55 studs de altura con velocidad vertical de −3 o menor. Radio normal de 1.45, picada de 1.85 y rebote lateral hasta 2.2. El huevo gana 1.5 segundos de protección, puede escapar tras cinco y reaparece medio segundo después. La captura entrega un solo poder. Meteorito se limita al descenso rápido en esta prueba. El vuelo usa desgaste progresivo por altura.

## Arte

El exportador reconstruye formas y articulaciones de Brisa para crear Alba con otra paleta. Los conos se aproximan con piezas redondeadas. Para regenerar desde games/roblox ejecuta `blender --background --disable-autoexec ../../assets/blender/Jinetes.blend --python-exit-code 1 --python tools/export_rider.py`. Isla.blend sirve de referencia visual. El escenario reducido se genera en Scene.luau.

## Validación

Ejecuta `luau tools/check.luau` y `luau-analyze src/shared/Simulation.luau tools/check.luau`. En Studio usa Play para observar la isla, probar cada control y verificar que la pantalla deje libre el aterrizaje. En Server & Clients compara derribos y puntos en dos ventanas. Cierra una y verifica que vuelva el bot. No habilites API de producción.

En Play local se comprobó el HUD, la recepción de Espacio en servidor y, con posiciones controladas en una copia temporal, el derribo (+10), la captura (+5 y Meteorito) y el escape (+5). El archivo generado por Rojo no incluye esa secuencia. La comprobación Luau cubre también despegue y picada desde las cuatro plazas, recargas, rebotes y colisiones de plataforma.

En Servidor y clientes, selecciona 2 antes de iniciar. Cada cliente ve a Alba como personaje propio y tres colores distintos para los rivales. Se comprobó que al cerrar un cliente el otro continúa con tres bots. Una ventana local registró un error de CoreGui en CreatorType y mostró temporalmente el aviso de traducción sobre la energía. Se desactivaron la ventana y la entrada del chat. El HUD quedó despejado en Play individual. Falta repetir con dos clientes y revisar el error de CoreGui.

Esta prueba prioriza teclado y mando. Quedan fuera controles táctiles, persistencia, vestidor, sincronización web, salas por código, música y publicación.

## Respuesta de los controles

Play envía dirección y botones hasta 30 veces por segundo con envío inmediato de aleteos y poderes. El jugador local espera el estado confirmado del servidor (20 Hz). Scene suaviza el modelo y Play vuelve a suavizar el seguimiento de cámara. Las frecuencias de red son distintas de los FPS de pantalla.

En Luau, con dirección horizontal constante desde reposo y pasos de 1/60 s, alcanzar el 90 % de la velocidad objetivo tomó 28 pasos en vuelo (467 ms) y 13 caminando (217 ms). Al invertir la dirección en ese punto, cambiar el signo de la velocidad tomó 8 y 4 pasos respectivamente. Esto mide aceleración de la simulación. Falta medir tiempo de fotograma, latencia hasta el primer cambio visible y tráfico en Studio. Aún no se puede atribuir la lentitud al equipo, al motor o al juego.
