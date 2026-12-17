# Progreso

## Aventura libre · EGG-1001

Propuesta de implementación para [Aventura libre](../AVENTURA.md). Mantener un registro por perfil y sesión con revisión creciente, acumulados y estado abierto o cerrado. No crear una partida por cada guardado.

- Leer la última revisión, aplicar solo la diferencia de recompensas y escribir registro, perfil y réplica en una transacción. Ignorar revisiones repetidas, atrasadas o posteriores al cierre. Contar la sesión una vez al finalizar.
- Si el jugador vuelve tras una interrupción, conservar los premios confirmados y empezar otra aventura. No contabilizar una victoria por cerrar la pestaña. Ocultar la página permite intentar una escritura, sin garantía de que el navegador la complete.
- Conservar las rondas v1 como cerradas. Antes de cambiar el esquema, adaptar validación, respaldo y fusión para distinguir sesiones parciales de rondas completas. Nunca sumar dos instantáneas de la misma sesión.

## Implementado en 1.9

core/progress.ts valida el invitado y calcula un nuevo perfil y resumen sin mutar la entrada. El adaptador profile.ts abre IndexedDB eggbound v1, almacén profiles, clave guest. Un registro {version: 1, id} con 128 bits aleatorios por origen y perfil de navegador. El menú muestra seis dígitos hexadecimales. El ID no autentica. Si el acceso falla o la versión es desconocida se usa una sesión temporal sin sustituir el original. Borrar datos del sitio puede eliminarlo. No asumir continuidad entre archivo local, web e iframe.

menus.ts guarda preferencias de sonido, vibración y cámara con prefijo egg-. stats en arena.ts acumula la ronda. Revisar reset, pickup, step y results. SaveManager es del clásico.

EGG-202 · reset genera un ID de ronda. results copia puntuación, puesto y stats antes de esperar. saveRound comprueba la clave [round, perfil, ronda] y agrega resumen v1 e incrementa rounds y plumes en una transacción. Contadores ausentes equivalen a cero. Cada pluma suma una unidad. Abandonar antes del resultado descarta la ronda. El historial crece una entrada por ronda.

EGG-203 y EGG-903 · Autoguardado público al cerrar la ronda, con aviso de éxito o fallo. El contador de portada muestra las plumas acumuladas. Solo en desarrollo, abrir `/?dev-saves` con Vite para acceder a Respaldo → Descargar copia o Importar copia. El JSON contiene format eggbound, version 1, profile y rounds. Un invitado antiguo sin contadores parte de cero. core/backup.ts valida versiones, IDs, estadísticas y totales. Se unen rondas del mismo perfil por ID. Duplicados exactos se omiten, conflictos abortan todo. Otro invitado requiere confirmación y un perfil vacío. Las preferencias de dispositivo se quedan en el navegador.

La clave backup replica solo la cabecera y comparte los registros de ronda. Si guest se daña, comprobar la réplica contra el historial antes de restaurar. No sobrescribir versiones futuras. Esperar al commit antes de anunciar el guardado. Borrar el sitio elimina ambas cabeceras y las rondas. Usar el archivo externo en un perfil vacío para recuperar un historial perdido. Sin sincronización automática. Falta probar el iframe de itch.io.
