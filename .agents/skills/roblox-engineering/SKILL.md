---
name: roblox-engineering
description: Integrar Studio, Rojo, cámara y replicación en la versión Roblox de Eggbound.
---

Revisa default.project.json antes de cambiar rutas. El servidor asigna plazas y reemplaza jugadores por bots. La isla y los modelos son locales. Los mensajes Flight llevan intención de entrada al servidor y estado confirmado al cliente. Un cambio de vista nunca debe modificar el resultado de un impacto.

Para problemas de replicación, compara dos clientes en Server & Clients. Verifica plaza, puntos, transformación y retorno del bot tras salir. Para problemas visuales, comprueba Play con jugador. Si Studio requiere login, informa qué verificaste fuera del motor.
