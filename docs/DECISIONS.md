# Decisiones

| Estado | Elección | Motivo |
|---|---|---|
| Vigente | Three.js y TypeScript con Vite | Conservar el juego y sus controles |
| Vigente | Tickets locales y consultas con TypeScript instalado | Contexto reducido sin servicio de indexación |
| Vigente para nuevas reglas | [Modularización gradual](ARCHITECTURE.md#modulos-portables) | Mantener reglas independientes de motor y plataforma, con juego local |
| Vigente | Autoguardado local y perfil versionado | Recuperar progreso sin pasos manuales. Reservar el JSON para desarrollo |
| Vigente | IndexedDB para invitado local | Recarga offline validada en Chrome. Falta iframe |
| Propuesta | Supabase | Validar identidad opcional, permisos y conflictos |
| Propuesta | Node y Colyseus con autoridad del servidor | Validar latencia y consistencia con dos equipos |
| Vigente | itch.io privado para navegador de PC | Validar teclado y mando antes de otras plataformas |
| Vigente | Menú HTML y CSS sobre la escena Three.js | Separar navegación, presentación y simulación. Solo mostrar opciones disponibles y reservar los archivos de respaldo al desarrollo |
| Propuesta | [Steam con cliente web empaquetado y Roblox como adaptación](STACK.md#portabilidad-a-steam-y-roblox) | Priorizar reglas y datos portables. Validar un prototipo por destino antes de migrar |
