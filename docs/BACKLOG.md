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
- DONE RBX-108 · Dos clientes confirmaron el mismo derribo, huevo, captura, Meteorito y 15 puntos. La sustitución al salir se comprobó en la sesión previa.

## Rendimiento y respuesta en Roblox

Resultados y método en [MVP](roblox/MVP.md#respuesta-de-los-controles). Ahora toca contrastar las mediciones de Studio con juego en primer plano.

- ACTIVE RBX-109 · P0 · [Auditoría](roblox/RENDIMIENTO.md) completada en Studio automatizado. 60 FPS con Radeon 780M tras reabrir Studio. Comparar Present y FPS en pantalla física con la misma compilación en ambas GPU y alimentación constante.
- DONE RBX-110 · P1 · Predicción local con confirmación a 20 Hz. Sin aumentos de frecuencia. Verificados el aleteo con retraso, la transición de huevo y el marcador de ambos clientes.
- ACTIVE RBX-111 · P1 · Vuelo a 200 ms, inversión a 67 ms y seguimiento de cámara más rápido. Validar precisión del aterrizaje y cancelación de R3 con mando físico.
- CONDICIONAL RBX-112 · P1 · Si hay fotogramas lentos, localizar el coste dominante en cliente o servidor. Comparar animación de jinetes, escena, sombras y simulación. Optimizar solo lo medido y repetir RBX-109. Registrar diferencia del p95 y verificar que se distinguen poderes, huevos y aterrizajes.
- ACTIVE RBX-113 · P2 · Repetir la prueba tras los cambios y comparar con la referencia. Objetivos orientativos de 60 FPS en el equipo actual y 30 FPS en un dispositivo modesto. Si solo se dispone de Studio, dejar pendiente la prueba en hardware real. Confirmar con dos clientes que un mismo derribo, captura y desconexión producen resultados coherentes.

Después de validar el vuelo, decidir si entran la asistencia suave, el guardado Roblox y los coleccionables. Sin publicación ni cobros en este incremento.
