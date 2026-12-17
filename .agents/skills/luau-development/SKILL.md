---
name: luau-development
description: Portar y ajustar reglas de vuelo, contactos o huevo en el núcleo Luau de Eggbound.
---

Mantén Simulation.luau ejecutable sin servicios de Studio. Las unidades son studs y segundos. Los toques se consumen una vez aunque el servidor procese varios pasos. Al tocar colisiones comprueba la separación interpolada al cruzar el casco y una plataforma interpuesta.

Desde games/roblox usa luau tools/check.luau y luau-analyze src/shared/Simulation.luau tools/check.luau. Para comparar la referencia web lee únicamente el tramo pertinente de games/web/src/core. Conserva explícitas las diferencias de balance.
