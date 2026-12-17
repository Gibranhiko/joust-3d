# Decisiones

| Estado | Elección | Motivo |
|---|---|---|
| Vigente | [Seguimiento general y asistencia de picada independientes](ASISTENCIA.md) | Facilitar el recorrido y el ataque sin forzar la vista hacia los enemigos ni ampliar colisiones |
| Vigente | [Aventura libre](AVENTURA.md) como único modo del MVP | Combate y exploración comparten isla. El jugador decide cuándo cerrar y el tiempo activo se muestra al final |
| Vigente | Guardado incremental por aventura | Conservar recompensas durante sesiones largas y separar el progreso personal de la clasificación de sesión |
| Vigente | Three.js y TypeScript con Vite | Conservar el juego y sus controles |
| Vigente | Tickets locales y consultas con TypeScript instalado | Contexto reducido sin servicio de indexación |
| Vigente para nuevas reglas | [Modularización gradual](ARCHITECTURE.md#modulos-portables) | Mantener reglas independientes de motor y plataforma, con juego local |
| Vigente | Autoguardado local y perfil versionado | Recuperar progreso sin pasos manuales. Reservar el JSON para desarrollo |
| Vigente | IndexedDB para invitado local | Recarga offline validada en Chrome. Iframe local validado, falta itch.io |
| Vigente en pruebas | [Servidor de salas local](SALAS.md) y vinculación con doble confirmación | Validar partidas y progreso entre navegadores sin contratar infraestructura |
| Propuesta | Supabase | Validar identidad opcional, permisos y conflictos |
| Propuesta | Node y Colyseus con autoridad del servidor | Validar latencia y consistencia con dos equipos |
| Vigente | itch.io privado para navegador de PC | Validar teclado y mando antes de otras plataformas |
| Vigente | Menú HTML y CSS sobre la escena Three.js | Separar navegación, presentación y simulación. Solo mostrar opciones disponibles y reservar los archivos de respaldo al desarrollo |
| Propuesta | [Steam con cliente web empaquetado y Roblox como adaptación](STACK.md#portabilidad-a-steam-y-roblox) | Priorizar reglas y datos portables. Validar un prototipo por destino antes de migrar |
