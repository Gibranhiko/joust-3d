# Roblox · Prueba de jugabilidad

Los [tickets web](../games/web/docs/BACKLOG.md) quedan pausados.

- DONE RBX-100 · Etiqueta local web-mvp-v1 en 605fa90. Web verificada en su nueva carpeta.
- DONE RBX-101 · Separar games/web, games/roblox y assets/blender.
- DONE RBX-102 · Documentar arquitectura y decisiones.
- DONE RBX-103 · Guías de ingeniería en Roblox y reglas Luau.
- DONE RBX-104 · Instalar Studio, Rojo y Luau. Generar el archivo local de Studio.
- DONE RBX-105 · Preservar fuentes Blender y generar las piezas nativas de los jinetes.
- DONE RBX-106 · Alba, tres plataformas e isla verificadas en Studio. HUD despejado y cuatro salidas con espacio para volar.
- ACTIVE RBX-107 · Vuelo, energía, picada y centrado comprobados. Pendiente probar carrera, ritmo de aleteo y cancelación de R3 con mando físico.
- ACTIVE RBX-108 · Dos clientes y sustitución por bot comprobados. Falta comparar el mismo derribo y sus puntos en las dos pantallas.

## Rendimiento y respuesta en Roblox

Empezar por RBX-109. Usar la [referencia de movimiento](roblox/MVP.md#respuesta-de-los-controles). Abrir los cambios condicionales solo si los datos señalan el problema. Un cambio por prueba.

- TODO RBX-109 · P0 · Medir la lentitud. Tras 15 s de calentamiento, repetir tres recorridos de 60 s con vuelo, giro, picada y combate en Play con tres bots y en servidor local con dos clientes y dos bots. Registrar equipo, resolución, calidad, FPS, tiempo de fotograma mediano y p95, CPU/GPU, ping y tráfico. Medir diez aleteos desde reposo y separar entrada, respuesta del servidor y primer movimiento visible. Anotar datos no disponibles. Entregar tabla y causa probable en MVP.md.
- CONDICIONAL RBX-110 · P1 · Si tarda el primer movimiento, probar respuesta local del jinete y reconciliación con el servidor. Comparar con RBX-109 a 20 Hz antes de probar 30 Hz. Aceptar si baja la latencia visual sin saltos al aterrizar, doble impulso ni divergencias de puntos o huevos. Registrar coste de red.
- CONDICIONAL RBX-111 · P1 · Si el movimiento empieza pronto pero se siente pesado, comparar por separado aceleración, frenado y seguimiento de cámara. Probar 200 ms al 90 % en vuelo frente a 467 ms. Mantener velocidad máxima y comprobar precisión al caer, inversión de dirección y cancelación de R3 con teclado y mando.
- CONDICIONAL RBX-112 · P1 · Si hay fotogramas lentos, localizar el coste dominante en cliente o servidor. Comparar animación de jinetes, escena, sombras y simulación. Optimizar solo lo medido y repetir RBX-109. Registrar diferencia del p95 y verificar que se distinguen poderes, huevos y aterrizajes.
- TODO RBX-113 · P2 · Repetir la prueba tras los cambios y comparar con la referencia. Objetivos orientativos de 60 FPS en el equipo actual y 30 FPS en un dispositivo modesto. Si solo se dispone de Studio, dejar pendiente la prueba en hardware real. Confirmar con dos clientes que un mismo derribo, captura y desconexión producen resultados coherentes.

Después de validar el vuelo, decidir si entran la asistencia suave, el guardado Roblox y los coleccionables. Sin publicación ni cobros en este incremento.
