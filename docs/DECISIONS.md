# Decisiones

| Estado | Elección | Motivo |
|---|---|---|
| Vigente | Three.js y TypeScript con Vite | Conservar el juego y sus controles |
| Vigente | Tickets locales y consultas con TypeScript instalado | Contexto reducido sin servicio de indexación |
| Vigente para nuevas reglas | [Modularización gradual](ARCHITECTURE.md#modulos-portables) | Mantener reglas independientes de motor y plataforma, con juego local |
| Vigente | Perfil versionado, ID estable y respaldo JSON manual | Trasladar rondas sin duplicar recompensas |
| Vigente | IndexedDB para invitado local | Recarga offline validada en Chrome. Falta iframe |
| Propuesta | Supabase | Validar identidad opcional, permisos y conflictos |
| Propuesta | Node y Colyseus con autoridad del servidor | Validar latencia y consistencia con dos equipos |
| Propuesta | itch.io privado | Probar distribución antes de invertir en Steam |
| Propuesta | [Steam con cliente web empaquetado y Roblox como adaptación](STACK.md#portabilidad-a-steam-y-roblox) | Priorizar reglas y datos portables. Validar un prototipo por destino antes de migrar |
