# Arquitectura · 1.8

```mermaid
flowchart LR
  I[index.html] --> A[arena.ts]
  A --> P[poll]
  P --> S[step]
  S --> M[move / duel / steer]
  S --> D[draw]
  D --> V[motion / powerArt / escape]
  A --> W[valley / terrain / treasure]
  A --> F[sound / poof / sparks]
```

El diagrama resume responsabilidades. Para imports exactos consulta REPO_MAP.md. El bucle frame lee entrada, mezcla audio, subdivide el tiempo y dibuja. Los estados de jinetes, huevos y estadísticas viven en memoria junto a escena, DOM y efectos. Los bots deciden en move y steer. Geometría del jinete en riders.glb y música en feathers.mp3.

**Riesgos observados**

- kill, pickup y step mezclan reglas, contadores y efectos. Un replay o reintento de guardado podría duplicar premios si vuelve a ejecutar estas funciones.
- frame limita el delta a 100 ms y usa pasos de hasta 1/90 s. drama y reward ralentizan la simulación local. Replicar estas pausas globalmente congelaría a otros jugadores.
- La ruta clásica usa GameEngine y SaveManager. No hay enlace de ese guardado con el ciclo de arena.

**Extracción gradual propuesta**

1. Al añadir perfiles, separar un resumen de ronda con ID estable y datos simples. Adaptador local fuera de draw. Mantener stats como datos de la ronda.
2. Para la prueba de red, aislar una regla de contacto con entradas numéricas. El servidor resuelve el evento y cada cliente reproduce el efecto una vez. Separar reloj de simulación y presentación.
3. Extraer otras reglas solo al necesitarlas. Mantener juego sin red.

**Índice** · `npm run map` actualiza la foto de imports locales estáticos en src. Las consultas usan TypeScript en vivo. Impacto muestra hasta 12 ubicaciones por definición, incluyendo referencias que no son llamadas. No rastrea strings, efectos indirectos ni despacho dinámico. Buscar también con rg cuando corresponda.
