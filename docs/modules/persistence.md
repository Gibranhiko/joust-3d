# Progreso

Actual · profile.ts abre IndexedDB eggbound v1, almacén profiles, clave guest. Un registro {version: 1, id} con 128 bits aleatorios por origen y perfil de navegador. El menú muestra seis dígitos hexadecimales. El ID no autentica. Si el acceso falla o la versión es desconocida se usa una sesión temporal sin sustituir el original. Borrar datos del sitio puede eliminarlo. No asumir continuidad entre archivo local, web e iframe.

sound.ts guarda preferencias con prefijo egg-. stats en arena.ts acumula la ronda. Revisar reset, pickup, step y results. SaveManager es del clásico.

Propuesta EGG-202–203 · Separar ID de perfil e ID de ronda. Aplicar resumen y registrar ID en una transacción. Guardar antes del reinicio. Proteger la última copia válida al migrar. No persistir poderes ni objetos Three.js. Verificar aparte el iframe de itch.io.
