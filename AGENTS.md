# Eggbound

Lee PROJECT.md. Responde en español breve. Optimiza contexto. Consulta solo el ticket de docs/BACKLOG.md, los archivos y la guía de .agents/skills pertinentes. El proyecto activo es games/roblox. Consulta games/web únicamente al comparar una mecánica o por petición explícita. Los tickets EGG históricos se conservan allí.

Prioriza interacción y respuesta de controles. Distingue entre lógica verificada en Luau, generación del lugar y prueba real en Studio. Conserva la documentación afectada sin añadir procesos de CI. No publiques, actives servicios externos ni generes gastos sin autorización.

## Limpieza

- Mantén una sola compilación jugable en `../outputs/Eggbound.rbxlx`. Desde `games/roblox` usa `rojo build -o ../../../outputs/Eggbound.rbxlx`. Si Studio la tiene abierta, espera a que la libere. Conserva el historial en Git.
- Usa una carpeta temporal propia para cada prueba y retira sus archivos al terminar. Evita duplicar el proyecto. Respeta los originales, archivos abiertos y recuperaciones de Studio.
- Conserva solo capturas útiles en `../outputs/referencias/`. Actualiza la documentación existente en lugar de acumular informes.
