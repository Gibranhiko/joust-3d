# Salas privadas y progreso por red local

## Probar en un equipo

1. Ejecuta `npm run rooms` desde el repositorio y abre http://127.0.0.1:4180 en dos ventanas. Usa perfiles distintos de navegador para simular dispositivos independientes.
2. Elige **Sala privada → Crear sala**. En la segunda ventana, escribe el código de seis cifras en Sala privada y pulsa Entrar. El código también aparece en el HUD.
3. La sala admite cuatro personas y completa ocho plazas con bots. Las etiquetas J1 a J4 identifican a las personas. Cada jugador ve a Alba como su personaje. Los demás ven una montura asignada a la plaza. El vestidor se aplica localmente.
4. Pausa detiene los controles y la pantalla de quien la abre. El resto de la sala sigue jugando y el personaje queda expuesto. Terminar guarda el último marcador visto y libera la plaza. Otra partida vuelve a la aventura individual. Reingresar con el código inicia otra participación si queda alguien conectado.
5. Para cerrar el servidor, pulsa Ctrl+C en su terminal. El HTML portátil, el build estático y el servidor normal de Vite mantienen el juego individual.

## Dos equipos

Solo para una red privada de confianza. Arranca `npm run rooms -- 192.168.1.25` sustituyendo el ejemplo por la IPv4 privada del equipo servidor. Ambos abren la misma dirección con puerto 4180. No abrir puertos del router. HTTP local sin cifrado, cuentas ni protección para Internet. Algunos navegadores restringen el mando en HTTP fuera de localhost. No se han cambiado permisos de red ni firewall.

## Sincronizar

En portada elige **Sincronizar**. Genera un código en el primer equipo, escríbelo en el segundo y compara las cuatro cifras de verificación. Confirma en ambos solo si coinciden. Espera la confirmación de cada dispositivo antes de salir. Repite cuando quieras combinar nuevas aventuras.

- Se intercambian los registros de aventuras y sus recompensas tras ambas confirmaciones. El relay conserva datos en memoria hasta completar el intercambio o vencer dos minutos desde la creación. Límite de dos millones de caracteres por envío. Una interrupción puede dejar un dispositivo pendiente. Repetir es seguro para recompensas ya contabilizadas.
- Un perfil vacío puede recibir la identidad del otro. Dos historiales de invitados distintos no se reemplazan. Un mismo perfil combina registros compatibles por ID y revisión en una transacción local. El vestidor y preferencias son del dispositivo.
- El perfil depende del origen y navegador. Un archivo HTML, Vite, localhost, 127.0.0.1, una dirección LAN e itch.io pueden tener almacenamientos independientes. La sincronización requiere que las dos ventanas estén en el servidor de salas. No importa el historial de un HTML local automáticamente.

## Diseño y límites

`tools/rooms.mjs` sirve el juego compilado en memoria y rutas JSON del mismo origen. Sin servicio permanente. `src/core/room.ts` calcula la partida a 60 pasos por segundo. Solo recibe intenciones de movimiento y acciones. El navegador consulta con una solicitud en vuelo, interpola posiciones y mantiene cámara, sonido y efectos locales. Tras 300 ms sin entradas se neutraliza el mando y tras 20 s de inactividad de red se libera la plaza. La sala desaparece al quedar vacía.

La sala usa movimiento e IA simplificados. Comparte isla, contactos, balance y clasificación con el modo individual. No replica las pausas dramáticas globales. Se deben comparar vuelo, tiempos de captura y sensación con latencia real antes de distribuirla. Un sitio estático en itch.io necesita un servicio compatible con HTTPS para el modo compartido. No se ha desplegado ninguno.
