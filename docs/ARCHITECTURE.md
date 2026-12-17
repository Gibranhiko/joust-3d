# Arquitectura de la arena

```mermaid
flowchart LR
  I[index.html] --> A[arena.ts]
  A --> U[menus / titleScene / wardrobe]
  A --> T[core/targeting / followCamera]
  A --> X[core/adventure / secrets]
  A --> P[poll]
  P --> S[step]
  S --> M[move / duel / steer]
  M --> C[core/combat]
  C --> B[core/balance]
  A --> R[core/random]
  A --> G[profile] --> H[core/progress]
  S --> D[draw]
  D --> V[motion / powerArt / escape]
  A --> W[valley / core/island / treasure]
  A --> N[rooms / pair]
  N --> L[tools/rooms / tools/pair]
  L --> S2[core/room]
  S2 --> C
  A --> F[sound / poof / sparks]
```

El diagrama resume responsabilidades. Para imports exactos consulta REPO_MAP.md. El bucle frame lee entrada, mezcla audio, subdivide el tiempo y dibuja. Los estados de jinetes, huevos y estadísticas viven en memoria junto a escena, DOM y efectos. Los bots deciden en move y steer. Geometría del jinete en riders.glb y música en feathers.mp3.

El núcleo compila con ES2022 sin DOM. balance.ts concentra tiempos, movimiento, combate, habilidades y puntuación. random.ts crea secuencias independientes para decoración y simulación. La semilla de simulación corresponde al estado posterior a construir la isla en 8f6b795. Los cambios de decoración no deben avanzar esa secuencia.

En portada, titleScene.ts renderiza una cámara y actores propios sobre la isla sin ejecutar step. menus.ts controla foco, acciones y retorno entre vistas. arena.ts sigue siendo dueño de la ronda. La presentación de pausa no reinicia el reloj.

## Cámara y asistencia

[EGG-1106](ASISTENCIA.md) implementado en src/followCamera.ts. La cámara es presentación local. Separar el rumbo que interpreta el movimiento del ángulo visual interpolado. Si el jugador sostiene el stick, conservar la intención en coordenadas del mundo durante el recentrado automático. El giro manual sí actualiza la referencia de control. Usar tiempo de cuadro para suavizar la vista, con límites ante pausas.

EGG-1101 a 1103 concentran selección y predicción en `src/core/targeting.ts`. Pasar datos simples, obstáculos y dirección al núcleo. Devolver candidato, proyección y corrección acotada. Compartir la predicción entre indicador y movimiento. La decisión de impacto sigue en `resolveContact`. Mantener renderizado y audio fuera del núcleo. En [salas locales](SALAS.md) el servidor valida movimiento y contacto.

## Aventura libre

[EGG-1001 a EGG-1006](AVENTURA.md) implementados. core/adventure.ts calcula puestos y objetivos. secrets.ts presenta las siete piezas y wardrobe.ts aplica el aspecto sin tocar colisiones.

- Crear el ID al iniciar cada aventura. Compartir una ruta de cierre para resumen y salida directa. Congelar una sola instantánea antes de cualquier reinicio. En red, cerrar la participación local y dejar activa la sala.
- Separar tiempo activo y tiempo de simulación. El primero acumula segundos reales durante juego visible y activo. El segundo conserva pausas dramáticas, recargas y eclosión. El modo huevo conserva su cambio de ritmo musical.
- Calcular clasificación, empate y bono de líder en una única regla del núcleo. Reutilizar su resultado en corona, combate, tabla y cierre. Derivar los objetivos de las estadísticas existentes.
- Guardar fuera de draw y de los subpasos físicos. Aplicar el [contrato de progreso](modules/persistence.md).

**Riesgos observados**

- kill, pickup y step mezclan reglas, contadores y efectos. Un replay o reintento de guardado podría duplicar premios si vuelve a ejecutar estas funciones.
- frame limita el delta a 100 ms y usa pasos de hasta 1/90 s. drama y reward ralentizan la simulación local. Replicar estas pausas globalmente congelaría a otros jugadores.
- La ruta clásica usa GameEngine y SaveManager. No hay enlace de ese guardado con el ciclo de arena.

## Módulos portables <a id="modulos-portables"></a>

Aplicar al crear reglas o modificar una mecánica que se pueda aislar. Extraer una regla a la vez, sin reorganizar el resto de arena.ts.

| Responsabilidad | Límite |
|---|---|
| Reglas y balance | Mantener en `src/core/`. Importar solo otros módulos del núcleo, incluso para tipos. Recibir datos simples y devolver resultados explícitos. |
| Coordinación | arena.ts transforma teclas y mando en acciones, llama a las reglas y aplica cada resultado una vez. En red, el servidor decide y el cliente presenta. |
| Plataforma | Mantener Three.js, DOM, audio, IndexedDB, red y futuros SDK fuera del núcleo. Los adaptadores dependen de las reglas. El núcleo funciona sin navegador ni motor. |

**Contrato de una regla**

- Usar números, cadenas, booleanos, listas y registros con campos explícitos. Convertir vectores y referencias de escena en coordenadas e IDs estables al entrar. Evitar índices de arreglo como identidad.
- Indicar unidades y ejes. Ejemplos del juego actual incluyen tiempo en segundos, velocidad en unidades de isla por segundo y altura positiva hacia arriba. Pasar el delta de simulación y cualquier valor aleatorio como entradas.
- Separar la decisión de sus efectos. Una regla de contacto devuelve pisotón, rebote o ausencia de contacto. Quien la llama modifica el marcador, crea el huevo o reproduce el sonido. La pausa visual sigue siendo local.
- Mantener el resumen de ronda separado del almacenamiento. core/backup.ts valida, migra y combina datos. profile.ts gestiona transacciones y progressMenu.ts refleja el progreso local. Solo el servidor de desarrollo carga devBackups.ts bajo petición.

**Comprobación al extraer** · Ejecutar la regla con datos simples sin iniciar la escena. Comparar el resultado con la mecánica actual, incluyendo un caso límite. Conservar los ejemplos junto a la [mecánica](modules/combat.md). La compatibilidad con Luau se considera pendiente hasta probar la [ruta de destino](STACK.md#portabilidad-a-steam-y-roblox).

**Índice** · `npm run map` actualiza la foto de imports locales estáticos en src. Las consultas usan TypeScript en vivo. Impacto muestra hasta 12 ubicaciones por definición, incluyendo referencias que no son llamadas. No rastrea strings, efectos indirectos ni despacho dinámico. Buscar también con rg cuando corresponda.
