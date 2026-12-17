---
name: game-ux
description: Revisar HUD, menús, accesibilidad, estados de poder y navegación con mando de Eggbound.
---

Haz una prueba de lectura durante el descenso. Deben verse rival, trayectoria y aterrizaje. Sitúa información persistente fuera de la franja inferior central.

- Distinguir equipado, ejecutándose, pendiente y recargando. Contrastar active, pending y cd con icono, modelo y aviso de botón. No presentar recarga como pérdida del poder.
- Probar Meteorito → recoger Dash en ejecución → terminar → activar Dash. El distintivo anterior debe desaparecer. Repetir al morir y reiniciar.
- Validar sin audio y sin depender solo del color. Mantener señal de forma o texto, contraste y foco visible.
- Recorrer menú, pausa y revancha solo con mando. Verificar que el botón de confirmar no provoque un salto accidental. Reportar si falta prueba física.

- Cada pantalla tiene una acción principal. Mostrar solo opciones funcionales, ayuda breve y errores comprensibles. Mantener IDs, archivos y diagnósticos fuera de la interfaz pública. Comprobar navegación completa con mando y retorno al foco anterior.
