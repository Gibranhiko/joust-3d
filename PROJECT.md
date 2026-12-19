# Eggbound · Roblox primero

Un lugar con Isla Corona, Isla Perdida y 70 superficies de aterrizaje elevadas, cuatro jinetes con bots que cubren las plazas libres. Objetivo de la prueba inicial: subir, apuntar, pisar, perseguir el huevo, equipar un poder o escapar. Sin cuenta atrás.

- Controles, cámara y HUD en games/roblox/src/client/Play.client.luau. Pistas de sesión en client/Guide.luau. Picada asistida con B o LT y mira automática en client/Targeting.luau.
- Jinetes y visibilidad en client/Scene.luau. Isla y luz en client/Environment.luau. client/Valley.luau usa los datos exportados de assets/blender/Valle.blend mediante tools/export_valley.py. Cascarón, gota y renacimiento en client/Shell.luau. Partículas y poderes visuales en client/Effects.luau. client/RiderMesh.luau usa los datos generados desde assets/blender/Jinetes.blend.
- Mar, corrientes, lava, gruta y escalas en shared/Routes.luau. Servidor, cliente y comprobación local llaman a Sim.configure antes de crear el mundo. Arte y partículas por proximidad en client/Expedition.luau.
- Captura y retorno en shared/Simulation.luau. Primer plano de derrota local en client/Defeat.luau, absorción en client/Shell.luau y visibilidad de obstáculos en client/Scene.luau.
- [Nidos](docs/roblox/MVP.md#hogar-y-progreso) en client/Nests.luau, reglas en shared/Simulation.luau y perfil en server/Profiles.luau. Studio usa memoria temporal.
- Rutas, recursos y catarinas en shared/Meadow.luau y client/Wildlife.luau.
- Poder instantáneo con X, cinco usos y mejora por diamante. Elección sin temporizador en client/PowerChoice.luau con LB/Y, R/Q o toque. Simulación en shared/Simulation.luau. Decisiones privadas de IA en server/Bots.luau. Servidor y validación en server/Match.server.luau.
- Herramientas y límites en [MVP](docs/roblox/MVP.md). Prioridades en [backlog](docs/BACKLOG.md).
- Web congelada en games/web. Referencia original en la etiqueta local web-mvp-v1. Para jugar abre `../outputs/Eggbound-Web.html`. Para desarrollar desde games/web instala dependencias con `npm ci` y usa `npm run dev`. Sin dependencia de Node para Roblox.
