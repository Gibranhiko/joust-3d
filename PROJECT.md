# Eggbound · arena 1.9

Juego web 3D de vuelos, pisotones, robo de poderes y escape como huevo. Una isla, un jugador y siete bots. Vite, TypeScript, Three.js. Arranque con `npm run dev` desde este directorio.

Entrada viva en index.html → src/arena.ts. classic.html → src/main.ts pertenece al prototipo anterior. Los documentos históricos de raíz pueden describir ese prototipo.

Reglas portables en src/core. Consultar balance con `npm run -s context -- balance`.

Hoy hay rondas de cinco minutos con resumen y plumas por ronda completada. Probar [EGG-1106](docs/ASISTENCIA.md) con y sin Cámara automática en Ajustes antes de implementar asistencia de picada. Después [Aventura libre](docs/AVENTURA.md) desde EGG-1001, antes de tutorial y red. Para navegar la UI usa `npm run -s context -- menus`. Pendientes en docs/BACKLOG.md. Stack en docs/STACK.md.

- Ubicación rápida con `npm run -s context` para ver temas. Ejemplos con `npm run -s context -- egg` y `npm run -s context -- impact pickup`.
- docs/ARCHITECTURE.md para límites y riesgos. docs/DECISIONS.md para acuerdos.
- docs/DESIGN_PILLARS.md para producto. docs/QUALITY.md para revisión.
