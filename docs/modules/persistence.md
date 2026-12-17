# Progreso

core/progress.ts valida el invitado y calcula un nuevo perfil y resumen sin mutar la entrada. El adaptador profile.ts abre IndexedDB eggbound v1, almacén profiles, clave guest. Un registro {version: 1, id} con 128 bits aleatorios por origen y perfil de navegador. El menú muestra seis dígitos hexadecimales. El ID no autentica. Si el acceso falla o la versión es desconocida se usa una sesión temporal sin sustituir el original. Borrar datos del sitio puede eliminarlo. No asumir continuidad entre archivo local, web e iframe.

sound.ts guarda preferencias con prefijo egg-. stats en arena.ts acumula la ronda. Revisar reset, pickup, step y results. SaveManager es del clásico.

EGG-202 · reset genera un ID de ronda. results copia puntuación, puesto y stats antes de esperar. saveRound comprueba la clave [round, perfil, ronda] y agrega resumen v1 e incrementa rounds y plumes en una transacción. Contadores ausentes equivalen a cero. Cada pluma suma una unidad. Abandonar antes del resultado descarta la ronda. El historial crece una entrada por ronda.

EGG-203 · Proteger la última copia válida al migrar. Probar interrupción y recuperación. Verificar aparte el iframe de itch.io.
