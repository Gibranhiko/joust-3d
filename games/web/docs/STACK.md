# Eggbound · stack y mantenimiento

Fuente de versiones resueltas en package-lock.json. Revisar al cambiar dependencias.

| Capa | Base al implementar EGG-201 | Uso |
|---|---|---|
| Distribución | HTML, CSS y JS estáticos | index.html para web, portable.mjs para un HTML autónomo |
| Arena | Three.js 0.180.0, GLB | Renderizado. Física y reglas propias en arena.ts |
| Navegador | Web Audio, Gamepad, IndexedDB, localStorage | Sonido, mando, perfil y preferencias |
| Desarrollo | Node, npm, TypeScript 6.0.2, Vite 7.3.8 | Servidor local y compilación. El jugador no instala Node |
| Clásico | Rapier 0.19.3 y Howler 2.2.4 en el proyecto | Revisar classic.html y sus imports antes de retirar paquetes |

La entrega individual es estática. [Salas privadas y sincronización local](SALAS.md) usan Node bajo demanda con HTTP y memoria temporal. Sin nuevas dependencias ni servicios contratados.

## Interfaz pública · 1.9

Objetivo inmediato en navegador de PC para itch.io. HTML y CSS sobre el mismo renderer de Three.js. Navegación común para teclado, ratón y mando estándar. La portada anima la escena sin avanzar la partida. Autoguardado en IndexedDB con avisos comprensibles. Las herramientas JSON se limitan a desarrollo. Verificar almacenamiento y foco en iframe antes de publicar.

## Portabilidad a Steam y Roblox

Prioridad propuesta · conservar la web y probar Steam para Windows primero. Evaluar Roblox como adaptación independiente si las pruebas justifican invertir en juego social. Ninguna ruta requiere cambiar el MVP ahora.

| Destino | Reutilización | Primera prueba antes de comprometerse |
|---|---|---|
| Steam | Empaquetar la arena web compilada con [Electron](https://www.electronjs.org/docs/latest/tutorial/tutorial-packaging). Mantener TypeScript, Three.js, DOM y audio. La [API de Steamworks](https://partner.steamgames.com/doc/sdk/api) es opcional | Abrir el ejecutable desde otra carpeta sin Vite ni red. Resolver rutas de recursos, jugar con mando, verificar audio, captura de ratón, FPS y recarga tras actualizar. Medir tamaño y coste de mantener Chromium antes de elegir el contenedor |
| Roblox | Reutilizar diseño, parámetros, ejemplos de contacto y modelos de Blender tras [validar la importación](https://create.roblox.com/docs/studio/importer). Adaptar controles, cámara, UI, físicas, sonido y red a Studio y [Luau](https://create.roblox.com/docs/scripting) | Una plataforma, dos jugadores y un ave. Comparar aleteo, pisotón, rebote y escape con la web. Acordar escala, ejes y articulaciones antes de portar la isla |

### Límites para los próximos tickets

Seguir el [contrato de módulos portables](ARCHITECTURE.md#modulos-portables). Para Roblox, evaluar [roblox-ts](https://roblox-ts.com/docs/) en un proyecto aislado con su propia configuración. Compilar primero la misma regla de contacto que usa la web y comparar los cinco casos de EGG-204 en Studio. Comprobar también el umbral exacto de picada. Si el compilador exige cambios específicos del motor, mantener el contrato y adaptar esa regla en Luau. Reservar [Roblox/js-to-lua](https://github.com/Roblox/js-to-lua) para conversiones puntuales revisadas. Ninguna herramienta sustituye las APIs web o Three.js por las de Roblox.

- **EGG-203** · [Formato JSON v2 con lectura v1](modules/persistence.md) disponible en desarrollo. Migrar al escritorio requiere una transferencia explícita. Conservar los IDs de ronda para evitar premios duplicados.
- **EGG-204** · Reutilizar resolveContact en la prueba de red con los [casos de referencia](modules/combat.md). Comparar ambos clientes con la decisión del servidor. Mantener modelos, audio, pausas y DOM en cada cliente.
- **Al tocar controles o balance** · Separar acciones como aletear de teclas y botones. Registrar unidades de tiempo, distancias y umbrales. Extraer solo las reglas que se vayan a probar. Evitar una capa universal para motores hipotéticos.

### Datos entre plataformas

En escritorio, evaluar un archivo de progreso por usuario con escritura atómica y [Steam Auto-Cloud](https://partner.steamgames.com/doc/features/cloud). Excluir el directorio interno de IndexedDB y las preferencias de hardware. En Roblox usar [DataStoreService](https://create.roblox.com/docs/cloud-services/data-stores) desde el servidor. Tratar el progreso de Roblox como independiente hasta validar identidad, políticas y conflictos. Un archivo local editable sirve para progreso personal, nunca para acreditar premios competitivos.

## Datos, caché y servidores

| Necesidad | Decisión actual | Cuándo revisarla |
|---|---|---|
| Estado en vivo | Jugadores, IA y físicas en memoria. Evitar escrituras por cuadro | Al compartir una partida, una sala autoritativa resuelve contactos y recompensas |
| Progreso | IndexedDB local por origen y perfil del navegador. [Guardado incremental](modules/persistence.md) por aventura. localStorage para preferencias y vestidor | Vinculación manual local. Evaluar persistencia remota solo al habilitar cuentas |
| Caché de datos | Sin Redis ni copia adicional de IndexedDB | Solo si mediciones muestran lecturas remotas repetidas o coordinación entre varios servidores |
| Distribución | Alojamiento estático HTTPS o HTML portátil. Sin service worker | Si controlamos las cabeceras, revalidar HTML y dar caché larga solo a recursos con hash. Probar una actualización real antes de prometer web offline |
| Multijugador | Node local opcional con simulación de sala y credenciales efímeras por plaza | EGG-204 verificado con dos clientes locales en memoria. Evaluar un único proceso Node con WebSocket seguro antes de escalar |

IndexedDB es la fuente local del progreso. Borrar datos, cambiar de origen o la [expulsión por el navegador](https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria) pueden dejar al jugador sin acceso. Probar el iframe de itch.io por separado. El ID invitado permite asociar datos locales, nunca autorizar operaciones remotas. Para publicar, consultar [caché HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Caching).

## Mantenimiento propuesto

- Preferir [Node LTS con soporte](https://nodejs.org/en/about/previous-releases), APIs nativas y pocas dependencias. Reproducir instalaciones con [npm ci](https://docs.npmjs.com/cli/v11/commands/npm-ci/) y conservar el lockfile.
- Revisar cada trimestre y antes de publicar. Consultar soporte y avisos, ejecutar npm audit incluyendo herramientas de desarrollo. Distinguir riesgo del cliente publicado, compilación y servidor local. Agrupar cambios rutinarios.
- Si llega un aviso grave aplicable, evaluar y mitigar de inmediato. Mantener Vite en localhost. Distribuir el build estático. Evitar actualizaciones forzadas sin revisar el diff.
- EGG-101 · Vite 7.1.6 → 7.3.8 como herramienta de desarrollo. Se actualizaron dependencias compatibles sin forzar versiones mayores. npm audit pasó de 20 paquetes señalados a 0 avisos en la revisión. Verificados tipos, build, arranque de arena y clásico en Chrome y perfil portátil sin conexión. Consultar [soporte](https://vite.dev/releases) y [avisos](https://github.com/vitejs/vite/security/advisories) en cada revisión.
