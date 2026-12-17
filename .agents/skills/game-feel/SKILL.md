---
name: game-feel
description: Afinar aleteo, cámara, animación, sonido y respuesta de impactos en Eggbound.
---

Aísla el instante del problema. Sigue entrada → cambio de velocidad → pose → cámara → sonido. Compara una toma sin efectos con la misma acción completa antes de tocar físicas.

- poll opera por cuadro y frame puede ejecutar varios pasos. Consumir un toque una vez y conservar toques válidos entre pasos. Comparar mantener, soltar y repicar.
- Distinguir tiempo visual, simulado y de audio. Si la pausa oculta una transformación, sincronizar modelo, humo y aparición con el mismo reloj visual. Evitar disparar sonido desde draw en cada cuadro.
- Para picadas conserva visible el objetivo debajo. Probar rotación manual durante seguimiento, techo bajo y cámara de huevo.
- Reservar el impacto fuerte para una confirmación inequívoca. Comprobar dos eventos rápidos y control recuperado tras la pausa.
