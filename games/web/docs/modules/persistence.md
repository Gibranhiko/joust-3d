# Progreso

## Aventura libre · EGG-1001

Contrato local para [Aventura libre](../AVENTURA.md). Mantener un registro por perfil y sesión con revisión creciente, acumulados y estado abierto o cerrado. No crear una partida por cada guardado.

- Leer la última revisión, aplicar solo la diferencia de recompensas y escribir registro, perfil y réplica en una transacción. Ignorar revisiones repetidas, atrasadas o posteriores al cierre. Contar la sesión una vez al finalizar.
- Si el jugador vuelve tras una interrupción, conservar los premios confirmados y empezar otra aventura. No contabilizar una victoria por cerrar la pestaña. Ocultar la página permite intentar una escritura, sin garantía de que el navegador la complete.
- Conservar las rondas v1 como cerradas. La versión 2 distingue sesiones parciales de las completadas. Nunca sumar dos instantáneas de la misma sesión.

## Perfil y registros v2

IndexedDB eggbound v1 conserva el almacén profiles. La versión del contenido es independiente. El invitado guest tiene ID aleatorio de 128 bits por origen, cantidad de aventuras cerradas, plumas, XP y siete bits de colección. El ID local carece de autoridad remota. Los perfiles v1 conservan sus plumas y rondas, sin XP retroactivo. Un cliente anterior que desconozca v2 puede entrar en modo temporal.

Cada clave [round, perfil, aventura] conserva la última revisión, duración activa, puesto, puntos, estadísticas, hallazgos y estado de cierre. Se guarda al recoger plumas o reliquias, cada 30 segundos activos, al pausar y al salir. Si se oculta la pestaña, se intenta pausar. Las posiciones y los poderes se reinician al recargar.

progressMenu.ts serializa las solicitudes. profile.ts lee la cabecera y el registro anterior en la misma transacción de escritura. core/progress.ts comprueba monotonicidad y acumula diferencias. Un punto nuevo equivale a un XP. Los hallazgos se unen por bits. Las siete piezas desbloquean el Huevo solar sin un segundo abono. El vestidor y los ajustes se guardan por dispositivo en localStorage.

Solo en desarrollo, abrir /?dev-saves para importar copias v1 o v2 y exportar v2. core/backup.ts verifica totales antes de fusionar. Revisiones iguales con datos distintos abortan la operación. Cambiar de invitado requiere un perfil sin registros y confirmación.

La clave backup replica solo la cabecera y comparte los registros de ronda. Si guest se daña, comprobar la réplica contra el historial antes de restaurar. No sobrescribir versiones futuras. Esperar al commit antes de anunciar el guardado. Borrar el sitio elimina ambas cabeceras y las rondas. Usar el archivo externo en un perfil vacío para recuperar un historial perdido. Sin sincronización automática. [Vinculación local opcional](../SALAS.md) mediante pair.ts y tools/pair.mjs. Comparar las revisiones en ambas direcciones y rechazar cambios a una sesión cerrada. Falta probar el iframe de itch.io.
