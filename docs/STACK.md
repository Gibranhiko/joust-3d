# Eggbound · stack y mantenimiento

Fuente de versiones resueltas en package-lock.json. Revisar al cambiar dependencias.

| Capa | Base al implementar EGG-201 | Uso |
|---|---|---|
| Distribución | HTML, CSS y JS estáticos | index.html para web, portable.mjs para un HTML autónomo |
| Arena | Three.js 0.180.0, GLB | Renderizado. Física y reglas propias en arena.ts |
| Navegador | Web Audio, Gamepad, IndexedDB, localStorage | Sonido, mando, perfil y preferencias |
| Desarrollo | Node, npm, TypeScript 6.0.2, Vite 7.1.6 | Servidor local y compilación. El jugador no instala Node |
| Clásico | Rapier 0.19.3 y Howler 2.2.4 en el proyecto | Revisar classic.html y sus imports antes de retirar paquetes |

Sin Next.js, React, SSR ni backend activo. Conservar entrega estática mientras alcance. Evaluar el mantenimiento de un servidor antes de añadir red.

## Mantenimiento propuesto

- Preferir [Node LTS con soporte](https://nodejs.org/en/about/previous-releases), APIs nativas y pocas dependencias. Reproducir instalaciones con [npm ci](https://docs.npmjs.com/cli/v11/commands/npm-ci/) y conservar el lockfile.
- Revisar cada trimestre y antes de publicar. Consultar soporte y avisos, ejecutar npm audit incluyendo herramientas de desarrollo. Distinguir riesgo del cliente publicado, compilación y servidor local. Agrupar cambios rutinarios.
- Si llega un aviso grave aplicable, evaluar y mitigar de inmediato. Mantener Vite en localhost. Distribuir el build estático. Evitar actualizaciones forzadas sin revisar el diff.
- EGG-101 pendiente. Vite 7.1.6 quedó fuera de [soporte](https://vite.dev/releases). Revisar [avisos oficiales](https://github.com/vitejs/vite/security/advisories) y elegir el parche soportado de menor impacto. Verificar typecheck, build, arranque de ambas entradas y recarga del perfil portátil antes de adoptar el cambio.
