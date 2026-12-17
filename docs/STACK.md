# Eggbound · stack y mantenimiento

Fuente de versiones resueltas en package-lock.json. Revisar al cambiar dependencias.

| Capa | Base al implementar EGG-201 | Uso |
|---|---|---|
| Distribución | HTML, CSS y JS estáticos | index.html para web, portable.mjs para un HTML autónomo |
| Arena | Three.js 0.180.0, GLB | Renderizado. Física y reglas propias en arena.ts |
| Navegador | Web Audio, Gamepad, IndexedDB, localStorage | Sonido, mando, perfil y preferencias |
| Desarrollo | Node, npm, TypeScript 6.0.2, Vite 7.3.8 | Servidor local y compilación. El jugador no instala Node |
| Clásico | Rapier 0.19.3 y Howler 2.2.4 en el proyecto | Revisar classic.html y sus imports antes de retirar paquetes |

Sin Next.js, React, SSR ni backend activo. Conservar entrega estática mientras alcance. Evaluar el mantenimiento de un servidor antes de añadir red.

## Datos, caché y servidores

| Necesidad | Decisión actual | Cuándo revisarla |
|---|---|---|
| Estado en vivo | Jugadores, IA y físicas en memoria. Evitar escrituras por cuadro | Al compartir una partida, una sala autoritativa resuelve contactos y recompensas |
| Progreso | IndexedDB local por origen y perfil del navegador. Transacciones por ronda. localStorage solo para preferencias | Al recuperar en otro dispositivo, validar identidad, permisos por jugador, conflictos y respaldos. Evaluar Postgres administrado |
| Caché de datos | Sin Redis ni copia adicional de IndexedDB | Solo si mediciones muestran lecturas remotas repetidas o coordinación entre varios servidores |
| Distribución | Alojamiento estático HTTPS o HTML portátil. Sin service worker | Si controlamos las cabeceras, revalidar HTML y dar caché larga solo a recursos con hash. Probar una actualización real antes de prometer web offline |
| Multijugador | Sin proceso permanente ni credenciales de servidor en el cliente | EGG-204 prueba dos clientes. Evaluar un único proceso Node con WebSocket seguro antes de escalar |

IndexedDB es la fuente local del progreso. Borrar datos, cambiar de origen o la [expulsión por el navegador](https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria) pueden dejar al jugador sin acceso. Probar el iframe de itch.io por separado. El ID invitado permite asociar datos locales, nunca autorizar operaciones remotas. Para publicar, consultar [caché HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Caching).

## Mantenimiento propuesto

- Preferir [Node LTS con soporte](https://nodejs.org/en/about/previous-releases), APIs nativas y pocas dependencias. Reproducir instalaciones con [npm ci](https://docs.npmjs.com/cli/v11/commands/npm-ci/) y conservar el lockfile.
- Revisar cada trimestre y antes de publicar. Consultar soporte y avisos, ejecutar npm audit incluyendo herramientas de desarrollo. Distinguir riesgo del cliente publicado, compilación y servidor local. Agrupar cambios rutinarios.
- Si llega un aviso grave aplicable, evaluar y mitigar de inmediato. Mantener Vite en localhost. Distribuir el build estático. Evitar actualizaciones forzadas sin revisar el diff.
- EGG-101 · Vite 7.1.6 → 7.3.8 como herramienta de desarrollo. Se actualizaron dependencias compatibles sin forzar versiones mayores. npm audit pasó de 20 paquetes señalados a 0 avisos en la revisión. Verificados tipos, build, arranque de arena y clásico en Chrome y perfil portátil sin conexión. Consultar [soporte](https://vite.dev/releases) y [avisos](https://github.com/vitejs/vite/security/advisories) en cada revisión.
