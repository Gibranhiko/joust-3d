---
name: threejs-engineering
description: Diagnosticar rendimiento, recursos GPU y límites entre Three.js y simulación en Eggbound.
---

Identifica la entrada activa. Un bundle de física del clásico no demuestra coste de ejecución en arena.

- Reproduce con misma resolución, bots y cámara. Compara tiempo de cuadro y renderer.info.render.calls, triangles y memory antes y después. Si bajar resolución ayuda, investiga carga de píxeles. Si domina CPU, perfila move, step y draw.
- En reinicios distingue objetos compartidos de instancias. Retirar un mesh de escena no libera geometrías, materiales y texturas. Liberar al terminar el último propietario. Revisar listeners, mixers y audio al repetir.
- Evita asignaciones por paso cuando el perfil las señale. Conserva el límite de subpasos y verifica contactos bajo cuadros lentos.
- Para compartir reglas devuelve datos o eventos simples, manteniendo DOM, WebGL y audio en el cliente.
