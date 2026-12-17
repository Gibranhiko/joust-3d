---
name: roblox-engineering
description: Desarrollar Eggbound en Roblox con Studio y Rojo. Auditar FPS bajos, cámara, respuesta de controles, Luau, modelos, red y persistencia.
---

Revisa default.project.json antes de cambiar rutas. El servidor asigna plazas y reemplaza jugadores por bots. La isla y los modelos son locales. Los mensajes Flight llevan intención de entrada al servidor y estado confirmado al cliente. Un cambio de vista nunca debe modificar el resultado de un impacto.

Para problemas de replicación, compara dos clientes en Server & Clients. Verifica plaza, puntos, transformación y retorno del bot tras salir. Para problemas visuales, comprueba Play con jugador. Si Studio requiere login, informa qué verificaste fuera del motor.

## Diagnóstico de lentitud

- Traza el proyecto que carga Rojo desde games/roblox/default.project.json. Separa las dependencias reales del código web archivado. Sigue una entrada hasta el modelo, la cámara, la confirmación de Flight y el resultado del servidor.
- Distingue FPS, pasos simulados por segundo, frecuencia efectiva de mensajes y tiempo hasta el primer movimiento. Compara tiempo de pared con dt acumulado. Mide mediana y p95, muestra y escenario. No deduzcas la GPU a partir del ping ni del tiempo de un callback.
- En copias locales desechables, controla cámara, foco, resolución, calentamiento y duración. Compara el juego completo con modelos ocultos, animación detenida, red suspendida y un lugar sin lógica. Comprueba que cada cambio altere la métrica prevista. Repite el control inicial al final para detectar deriva.
- Usa [Stats](https://create.roblox.com/docs/reference/engine/classes/Stats) y [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) para separar coste de scripts, física, renderizado y espera. Si un contador carece de unidades verificadas, conserva el valor crudo. No sumes tiempos de hilos que trabajan en paralelo.
- Prueba retrasos y aleteos breves con Luau. Verifica entrada única, reconciliación, cámara y autoridad de contactos. Reporta evidencia, hipótesis, alcance y siguiente experimento por prioridad. Sigue la [guía de optimización](https://create.roblox.com/docs/performance-optimization/improve) solo para costes demostrados. Mantén las sondas fuera del lugar distribuido.
