# MVP 2.0 · TODO → ACTIVE → DONE

Una línea por ticket. Antes de mover a DONE comprueba el resultado indicado.

## Cámara y asistencia de picada

[Historias y criterios](ASISTENCIA.md). Comparar primero la cámara sola. La asistencia viene apagada. Activar Suave o Intensa en Ajustes. Falta probar la sensación con mando físico.

- DONE EGG-1106 · P0 · Cámara de seguimiento suave y giro libre, incluido el modo huevo. Comparar encendida y apagada en Ajustes. Pendiente valoración con mando físico.
- DONE EGG-1101 · P0 · Elegir un objetivo alcanzable y estable bajo el jugador.
- DONE EGG-1102 · P0 · Proyectar el aterrizaje y distinguir una oportunidad real de pisotón.
- DONE EGG-1103 · P0 · Ayudar a dirigir una picada intencional con corrección limitada y cancelable.
- DONE EGG-1104 · P1 · Afinar el encuadre vertical de ataque sin girar hacia el rival.
- DONE EGG-1105 · P1 · Ajustar por separado la cámara automática y la intensidad de la asistencia de picada.

## Aventura libre

Un modo para explorar y combatir. [Historias y criterios de aceptación](AVENTURA.md). Validado localmente con tiempo simulado, reintentos y recarga.

- DONE EGG-1001 · P0 · Guardar avances durante la sesión y recuperar lo confirmado sin duplicados.
- DONE EGG-1002 · P0 · Jugar sin cuenta atrás, con siete bots, reapariciones y recursos renovables.
- DONE EGG-1003 · P0 · Terminar voluntariamente, guardar y consultar resultado, ganador y duración.
- DONE EGG-1004 · P0 · Mostrar clasificación, plumas y corona dinámica sin tapar el descenso.
- DONE EGG-1005 · P1 · Mostrar tres objetivos opcionales por aventura.
- DONE EGG-1006 · P1 · Acumular experiencia entre aventuras sin afectar el marcador.

## Experiencia 1.9 entregada

- DONE EGG-901 · P0 · Identidad visual común, acción principal y foco legible en PC.
- DONE EGG-902 · P0 · Portada con protagonista animado e isla en vivo. Jugar en una acción y ayuda aparte.
- DONE EGG-903 · P0 · Autoguardado discreto, aviso de fallos y herramientas de respaldo solo en desarrollo.
- DONE EGG-904 · P0 · Navegar portada, ayuda, ajustes, pausa y resultados con mando y teclado sin activar acciones de juego.
- DONE EGG-905 · P0 · Ajustes independientes y pausa con continuar, terminar y salir al menú.

Verificación local en Chrome con teclado, ratón y mando estándar simulado. Validar mando físico e iframe en EGG-908.

## Mejoras de experiencia

- DONE EGG-906 · P1 · Pulir el resumen de EGG-1003 con animaciones y detalle secundario. Comparar récords solo entre sesiones equivalentes.
- DONE EGG-907 · P1 · Tutorial contextual que desaparece al demostrar cada habilidad.
- TODO EGG-908 · P0 antes de publicar · Probar build en iframe privado de itch.io con audio, foco, mando físico y guardado. Iframe local validado a 960×540. Coordinar la prueba externa con EGG-801.

## Fundamentos y hoja de ruta

- DONE EGG-100 · Guías, skills, mapa y consulta local de símbolos.
- DONE EGG-101 · Mantenimiento · Vite 7.3.8 y dependencias revisadas. Arena, clásico y portable validados.
- DONE EGG-102 · Resolver contactos, onda de meteorito y puntos de combo sin Three.js.
- DONE EGG-103 · Compartir balance principal entre reglas, modelos y HUD.
- DONE EGG-104 · Separar secuencias de decoración y simulación conservando la secuencia previa.
- DONE EGG-105 · Separar validación y acumulación del progreso de IndexedDB.
- DONE EGG-201 · 1.9 · Perfil invitado con ID estable y esquema versionado. Recarga sin red verificada en Chrome con el HTML portátil.
- DONE EGG-202 · 1.9 · Resumen y plumas por ronda completada. Verificados duplicados, reinicio y recarga offline.
- DONE EGG-203 · 1.9 · Migración, respaldo JSON e indicador local. Verificados recuperación, importación idempotente, escritura abortada y juego sin almacenamiento.
- DONE EGG-204 · 1.9 · Prueba acotada de red. Dos clientes ven el mismo contacto sin compartir pausas visuales.
- DONE EGG-301 · 1.10 · Cinco sombreros, cinco plumajes y tres gestos. Equipamiento persistente y poderes distinguibles.
- DONE EGG-401 · 1.11 · En la misma aventura, siete huevos ocultos desbloquean el octavo una sola vez.
- DONE EGG-501 · 1.12 · Vinculación opcional y sincronización. Recuperar en otro dispositivo sin sobrescribir avances en conflicto. [Vinculación local](SALAS.md) validada entre perfiles independientes, sin nube.
- ACTIVE EGG-601 · 1.13 · Dos equipos coinciden en eliminaciones, huevos y marcador al mismo instante. Un jugador puede salir sin cerrar la sesión del otro. Verificado en dos clientes locales. Falta repetir en dos equipos físicos.
- DONE EGG-701 · 1.14 · Sala privada por código, hasta cuatro humanos, bots hasta ocho y entrada o salida individual. Verificado en servidor local.
- TODO EGG-801 · 2.0 · Validar sesión privada en itch.io, reingreso y recuperación de progreso entre dispositivos.

Fuera del MVP quedan construcción, jefes, nuevas islas, chat, matchmaking público, tienda, táctil y Steam.
