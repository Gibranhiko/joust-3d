# Eggbound · Primer lugar local

## Prueba familiar · RBX-287 a 293

La ruta prevista es [Invite early testers](https://create.roblox.com/docs/production/publishing/publish-games-and-places#invite-early-testers) en Studio. Puede haber diez invitaciones y solo cuatro plazas simultáneas en este juego. Para un creador de 18 años o más, una cuenta menor de 16 requiere amistad de confianza y por debajo de 9 también requiere aprobación parental. Aplican las restricciones familiares de contenido. Revisar la elegibilidad con el titular y comprobar que el acceso de prueba no tenga coste antes de invitar. No se ha publicado ni comprobado la elegibilidad de cuentas concretas. Validar que entren al mismo servidor en RBX-294.

Touch.luau usa el área segura de la interfaz en horizontal. Arrastrar la palanca para andar, llevarla al borde para correr y deslizar fuera de controles para girar. Aletear permite pulsaciones y vuelo sostenido. En huevo solo queda Brincar y se requieren pulsaciones sucesivas. Picada usa la ayuda de descenso. Poder pasa a Nido al poder construir. La nota musical cambia el volumen. Play conserva la misma predicción y los mismos mensajes de entrada para los tres dispositivos.

Identity.luau asigna por plaza ★ Alba, ♥ Brasa, ◆ Chispa y ▲ Brisa. La identidad dura esa ocupación de plaza. El indicador propio aparece en el marcador. Las demás etiquetas muestran nombre visible o bot, se ocultan por geometría o a más de 52 studs y siguen al huevo. Se destruyen con la sombra de la plaza. No se guardan nombres ni se crean servicios de grupo.

## Flujo

Desde games/roblox, Rojo 7.8.0 genera Eggbound.rbxlx con [el proyecto](../../games/roblox/default.project.json). Para desarrollar en vivo, inicia `rojo serve` y conecta el plugin desde Studio en un lugar de pruebas. Reinicia Studio si ya estaba abierto al instalar el plugin. El archivo generado abre sin el plugin. Los scripts de este repo son la fuente de los cambios.

En Windows las herramientas locales están en `%LOCALAPPDATA%\EggboundTools`. Si la terminal se abrió antes de instalar, abre otra para actualizar el PATH. Luau CLI 0.750 permite comprobar las reglas sin publicar el lugar.

## Simulación

Match.server controla cuatro plazas. La entrada solicita dirección, aleteo, carrera, picada y uso de poder. El servidor valida la magnitud, limita la frecuencia y neutraliza controles antiguos. Ejecuta Simulation a 60 pasos por segundo y envía estados a 20 Hz. Play suaviza los rivales y calcula la cámara local. El servidor procesa hasta 250 ms de pasos por fotograma para absorber caídas breves de FPS.

El contacto compara la posición al cruzar 2.55 studs de altura con velocidad vertical de −3 o menor. Radio normal de 1.70 y picada de 2.10. Un cruce descendente válido hasta 2.20 fuera del centro hace rebotar al atacante y marea 0.35 s al rival. El contacto de lado conserva la componente tangencial. Hay que soltar y volver a pulsar picada tras un rebote. El huevo gana 1.5 segundos de protección, puede escapar tras cinco y reaparece medio segundo después. La captura siempre da cinco puntos. Solo se equipa un poder. El vuelo usa desgaste progresivo por altura.

## Exploración

Se empieza con Viento y cinco usos. X o F ejecuta al presionar. Cada uso consume un segmento de 20. Una alita o una captura recupera uno. Si repites la habilidad se llenan los cinco segmentos. Si ya llevas otra, eliges entre las dos. Al renacer se garantiza al menos un uso. Sin regeneración pasiva.

Las catarinas son blancos de práctica. El pisotón lanza al jinete a 16 studs/s hacia arriba. Se protege el impulso durante 200 ms y se descarta la orden de picada anterior hasta soltarla. La compresión, el sonido y las partículas avisan del rebote. Los roces, ondas de choque y ataques horizontales no las eliminan. Cada recurso y cada catarina se comparte entre jugadores y reaparece. El servidor decide los contactos.

Un diamante rellena vuelo y poder. El contorno y los segmentos dorados anuncian una mejora para el próximo uso válido. No se acumula. Intentar Meteorito desde tierra conserva la mejora. Mantener pulsado no repite el disparo. Se respetan la animación en curso y 180 ms de recuperación.

| Poder | Uso | Con diamante |
| --- | --- | --- |
| Viento | Salto y empuje a 4 studs | Mayor salto y empuje a 7 |
| Tornado | Columna de 0.4 s y radio 6, retrasa el aleteo 0.24 s | Radio 9 y retraso 0.32 s |
| Meteorito | Caída a 72 studs/s y onda de 9 studs | 86 studs/s y onda de 12 studs |
| Dash | Embiste, rebota hacia arriba o atrapa un huevo | Más distancia y empuje |

Mientras dure la protección de reaparición en combate o la inmunidad tras un choque, no se consume poder ni diamante. Fuera de combate se conserva la movilidad inicial. El mareo permite un remate desde arriba, sin daño automático. Viento dura 0.30 s, Tornado 0.65, Meteorito 0.80 y Dash 0.55. El diamante añade 0.20 s. En mareos de al menos 0.55 s, tres pulsaciones de aleteo recortan hasta la mitad. Mantener el botón no cuenta. Los bots esperan. Tras recuperarse hay 0.6 s de protección contra otro mareo. Las catarinas se detienen 1.5 s, dejan de empujar y conservan el premio del pisotón.

El empuje reduce el frenado durante 210 ms. Tornado cubre desde la base hasta el jinete y cada rival recibe como máximo un golpe por columna. El servidor confirma impactos y el cliente reproduce los acentos visuales y sonoros sin pausar el control. Tras una embestida se puede preparar una picada. Capturar termina el impulso para impedir mezclar poderes. Para convertirlos en huevo sigue haciendo falta pisarlos. Se mantiene un solo poder equipado.

## Primer vuelo

Isla Corona tiene radio 260, 34 plataformas principales, 17 superficies adicionales entre las rutas y la isla exterior, 176 pares de alas azules, 14 diamantes y 18 catarinas en nueve parejas. Se puede explorar indefinidamente. Las pistas de Guide se adaptan al teclado o mando y dejan de mostrarse al detectar la acción en la sesión. Los avisos de recompensa y huevo tienen prioridad. El perfil solo conserva los puntos históricos y el nivel del nido.

- Al sur, la ruta dorada atraviesa el jardín seguro y sube por plataformas a 4, 8, 12 y 16 studs. Hay desvíos laterales y un diamante detrás de las cascadas.
- El portal rojo lleva a la arena. El verde al sur de la arena vuelve al jardín. Se activan tras 36 pasos continuos en tierra dentro de 3.4 studs, sin empujón, mareo ni ataque. Se llega mirando hacia la ruta, con dos segundos de protección y bloqueo de portales. Bots y huevos quedan fuera. La señal, el remolino y la luz identifican el acceso. El sonido de proximidad y el cambio breve del campo de visión confirman el cruce.
- En el centro, la zona de duelo tiene radio 29. El bot de la segunda plaza espera más, anticipa menos y evita los poderes. Deja pasar el primer huevo del jugador y en los siguientes comienza a perseguirlo a los 3 s. Tras verlo como huevo espera 14 s antes de volver a elegirlo como jinete.
- En el este, la arena tiene radio 37. En solitario las plazas tres y cuatro se enfrentan entre sí. Cada jugador adicional sustituye a un bot, por lo que puede quedar una zona sin contrincante automático.

### Persecuciones

El círculo indica dónde se entra al combate. Simulation registra el territorio de cada participante en `fight`. La predicción, la mira y el servidor usan las mismas reglas. El aviso «Persecución» señala que salir del círculo aún permite contactos. Un explorador que nunca entró queda al margen.

- El combate normal continúa hasta 15 studs fuera del círculo. Un lanzamiento puede recorrer unos 23. El huevo y quien lo lanzó tienen hasta 30 studs de margen para la captura, con un máximo de 5 s para el perseguidor. Los pisotones y empujes siguen limitados a 15. La protección inicial del huevo, la eclosión a los 5.5 s y los portales mantienen sus reglas.
- Superar el margen borra la participación. Hay que volver a entrar para recuperarla. Entrar en el otro círculo cambia el territorio del jugador. El jardín queda lejos de ambos márgenes. Tras una captura exterior el jugador reaparece dentro de su zona.
- Los bots patrullan su zona, siguen a participantes y regresan por movimiento normal al perderlos. Pueden buscar recursos hasta 8 studs fuera de la arena. Cada 0.6 s (0.8 en huevo) comprueban si una orden de avance produjo desplazamiento. Si están atascados, giran lateralmente e intentan subir o brincar. El desvío es local y puede requerir varios intentos.

Las catarinas se pueden pisar en toda la isla. Wildlife alterna dos trípodes de patas solo a menos de 35 studs del jugador.

| Recurso | Recompensa | Reaparición |
| --- | --- | --- |
| Alas azules que aletean | 1 uso hasta el máximo y 1 punto | 12 s |
| Diamante dorado que gira y destella | Ambas barras al máximo, siguiente uso potenciado y 5 puntos | 32 s |
| Catarina | Rebote, 3 puntos y un uso si cabe. Cada sexta por jinete da 7 puntos y el efecto del diamante | 16 s |

Meadow genera las posiciones desde los datos compartidos. El servidor entrega los recursos compartidos al primer contacto válido. Los diamantes fuera de las zonas de combate tienen una espera individual de 32 s. Flight envía el paso de simulación y la disponibilidad para cada jugador. Wildlife anima los tres tipos de objetos. El mensaje de uso ganado solo aparece si hay incremento. Los efectos del diamante y los tonos usan recursos de Studio. Los bots buscan alitas cuando les queda poco poder e intercalan salidas de exploración con el combate.

## Contactos y visibilidad

El contacto lateral con una catarina empuja y da 1.2 s de inmunidad frente a otros roces. En el jardín inicial (Z ≥ 141, |X| ≤ 72) y en modo huevo el rebote es suave. Fuera del jardín el jinete pierde 10 de vuelo. Se respeta la protección inicial y el impulso de poderes. El pisotón tiene prioridad sobre el roce con la misma catarina.

La física usa cilindros para las plataformas de 3.35 studs de espesor, el núcleo del molino y los bloques de basalto. El resto de la vegetación y las cascadas conservan el paso libre. Targeting conserva Sim.crosses para validar la trayectoria de la picada. La cámara decide la visibilidad por separado con pruebas de oclusión entre el jinete y el ojo. Los objetos coleccionables en primer plano se atenúan localmente.

## Arte

El [exportador](../../games/roblox/tools/export_rider.py) lee las mallas de Brisa, Brasa y Chispa en Jinetes.blend. Alba usa Brisa con plumaje blanco. Se conservan las posiciones, rotaciones, dimensiones y colores de las piezas y se adaptan los materiales a SmoothPlastic. El exportador comparte una triangulación entre esferas UV con vértices idénticos. Los grupos rígidos de cuerpo, piloto, alas y patas mantienen la animación del cliente.

[RiderMesh](../../games/roblox/src/client/RiderMesh.luau) genera nueve plantillas locales una vez por cliente y libera la malla dinámica después de cada copia de tamaño fijo. Los cuatro jinetes clonan esas plantillas. Las mallas están ancladas y sin colisión. Si el cliente carece de permisos o memoria para alguna, se usan primitivas con las mismas transformaciones y se registra un aviso. En Studio verificar en Salida `Eggbound | Blender templates 9` antes de medir.

La prueba local no requiere subir archivos. Antes de publicar, revisar con el propietario la opción [Allow Mesh / Image APIs](https://create.roblox.com/docs/reference/engine/classes/EditableMesh) y sus condiciones. Para probar sin ese permiso en una experiencia publicada quedará activa la vista simplificada. No se ha habilitado ningún servicio en la cuenta.

Para regenerar desde games/roblox ejecuta `blender --background --disable-autoexec ../../assets/blender/Jinetes.blend --python-exit-code 1 --python tools/export_rider.py`. Isla.blend sirve de referencia visual. Isla Corona toma como referencia la pradera de la web y las islas de Blender. Mantener el contraste entre césped lima, piedra violeta y agua turquesa, con caminos cálidos que guíen hacia las cascadas. Evitar desenfoque y partículas persistentes sobre el punto de aterrizaje.

Scene construye la vista local a partir de los radios y alturas de Simulation. Environment genera decorado estático y luz. Effects reutiliza emisores y estelas por jinete. Los cambios de estado y contadores ya replicados disparan los efectos. Ningún efecto decide contactos, añade mensajes o requiere publicar assets. Tornado usa espirales turquesas, Meteorito brasas naranjas y Dash líneas doradas.

La sombra y la guía de caída quedan por encima del camino. Scene atenúa árboles y plataformas según la línea de visión. Cada jinete conserva sus propios emisores y limpia las estelas al cambiar de poder, pasar a huevo o reaparecer. Las texturas de humo y destellos vienen con Studio. Las plumas se aproximan con partículas alargadas.

Comparar tres intervalos de 30 s con P en Studio con la misma GPU, cuatro jinetes y calidad automática. Referencia local de 60 FPS y p95 de 18.0 a 18.2 ms. Revisar también los poderes en una copia temporal.

## Poderes y cadenas · RBX-342 a 354 y 389 a 395

Viento equipa directamente el primer poder del huevo. Sin selector, pausa de elección ni demostración. Repetir recarga los cinco usos. Un poder diferente añade un uso y ofrece dos botones con icono y nombre tras un acento visual local de 120 ms. No se detiene el servidor. El jugador puede seguir moviéndose y usando el poder actual.

| Selección | Teclado | Mando | Táctil |
|---|---|---|---|
| Equipado | R | LB | Icono izquierdo |
| Encontrado | Q | Y | Icono derecho |

Q y Y recuperan sus funciones de cámara y ajustes al cerrar la elección. La decisión no vence. Cada huevo sustituye la elección anterior. El cliente devuelve el número de captura con signo y el servidor valida la identidad de la oferta. Si hay un ataque en curso, el cambio espera a que termine. Escapar conserva el poder. Ser devorado devuelve Viento. El perfil recuerda descubrimientos y el cristal mediante bits acumulativos. La ayuda animada aparece solo al elegir un poder nuevo por primera vez.

Las catarinas y los jinetes comparten una cadena aérea. El aterrizaje o 2.5 s sin impacto la reinician. Las catarinas dan 3, 5, 8, 12 y hasta 15 puntos. El rebote del jinete alcanza 15 studs/s y el de la catarina 16.

## Validación

En pantalla táctil, el marcador se ancla a la derecha y los avisos ocupan el espacio entre los indicadores o una segunda fila. Al girar la pantalla se sueltan los controles. Los sectores se montan por proximidad y cada cliente crea las catarinas y coleccionables al entrar por primera vez en su radio visual. El servidor conserva la simulación y la autoridad sobre cada objeto.

Para repetir la [fase E](RENDIMIENTO.md#fase-e), separar el arranque de la primera entrada a la gruta y registrar qué cliente está en primer plano.

Ejecuta `luau tools/check.luau` y `luau-analyze src/shared/Simulation.luau tools/check.luau`. En Studio usa Play para observar la isla, probar cada control y verificar que la pantalla deje libre el aterrizaje. En Server & Clients compara derribos y puntos en dos ventanas. Cierra una y verifica que vuelva el bot. No habilites API de producción.

En Play local se comprobó el HUD, la recepción de Espacio en servidor y, con posiciones controladas en una copia temporal, el derribo (+10), la captura (+5 y Meteorito) y el escape (+5). El archivo generado por Rojo no incluye esa secuencia. La comprobación Luau cubre también despegue y picada desde las cuatro plazas, costes, rebotes y colisiones de plataforma.

En Servidor y clientes, selecciona 2 antes de iniciar. Cada cliente ve a Alba como personaje propio y tres colores distintos para los rivales. Se comprobó que al cerrar un cliente el otro continúa con tres bots. Una ventana local registró un error de CoreGui en CreatorType y mostró temporalmente el aviso de traducción sobre la energía. Se desactivaron la ventana y la entrada del chat. El HUD quedó despejado en Play individual. Falta repetir con dos clientes y revisar el error de CoreGui.

La prueba local admite teclado, mando y controles táctiles. Quedan fuera vestidor, sincronización web, salas por código y publicación.

## Cascarón y renacimiento

La presentación es local. El servidor mantiene la protección hasta 1.5 s, la captura entre 1.5 y 5 s y la salida a los 5.5 s. La gota reacciona a rivales cercanos. La primera grieta a los 4 s avisa que aún se puede capturar. A los 5 s desaparece la gota y el cascarón tiembla y se ilumina. Solo el escape confirmado muestra fragmentos dorados y al jinete creciendo en el mismo punto. Una captura inicia la [secuencia de derrota](#captura-y-visibilidad) y devuelve al jinete a su zona.

## Movimiento y respuesta

Simulation.motion reúne las velocidades del jugador (7, 16 y 19 studs/s al caminar, correr y volar). La gravedad de descenso es 36 studs/s² hasta 25 studs/s. La picada arranca con impulso y converge a 54 studs/s. El seguimiento actualiza la posición del mismo rival durante el descenso. La mira estima la llegada con la misma curva. Las pulsaciones permiten un aleteo cada 160 ms, mantener usa 300 ms y se guarda una solicitud de aleteo hasta 240 ms. La zona muerta de palanca es 13 %. El rebote conserva la dirección tangencial y reduce el frenado inicial. Cámara, polvo y vibración en mandos compatibles solo se aplican en el cliente.

Las acciones aprendidas se conservan en el perfil. El progreso aparece junto al nido y el puesto durante el combate se calcula con los puntos de esta sesión. La pista del huevo pasa de seguimiento a captura al terminar la protección. Tras el robo, el icono viaja al HUD y el anuncio del nido espera. La guía deja de proponer poderes ya usados.

## Entrada y audio local · RBX-296 a 304

Menu.luau permite elegir con ratón, toque, flechas o cruceta y confirmar con Enter o A. Retroceso o B vuelven atrás. Tab, Y o el engrane táctil abren los ajustes. M alterna el volumen musical. Cómo jugar adapta las indicaciones al dispositivo. El estado de la portada es local. No se envían controles hasta Jugar y se mantienen las reglas de seguridad del jardín. La orientación en portada afecta solo al dibujo del jinete.

La portada local muestra el nido, nombre visible y @usuario. El personaje empieza en el jardín seguro. Jugar da paso al vuelo. Ajustes en partida deja avanzar el mundo y anula los controles del jugador mientras está abierto. Música, efectos, vibración y cámara automática se ajustan por sesión. Solo los bots reciben nombres de personaje.

Studio usa copias privadas de los tres MP3 en content/sounds de la instalación activa. Los nombres son Eggbound-main.mp3, Eggbound-regular.mp3 y Eggbound-fight.mp3. Repetir la copia tras cambiar de instalación. La música conserva tono y velocidad. Transición de menú a jardín en 2 s, entrada a combate en 1.5 s con rivales cercanos y regreso en 3 s tras una tregua. Sin publicar archivos ni enlazar IDs de terceros.

## Picada asistida

El servidor toma decisiones de IA a 10 Hz y simula el movimiento a 60 Hz. Los bots se reparten rivales, buscan altura y anticipan el movimiento. Una vez iniciada la picada mantienen la dirección para permitir una esquiva. Tras fallar o rebotar se separan durante 0.8 s. Alternan combate, recargas y persecución de huevos.

En vuelo, Targeting busca cada 50 ms jinetes vulnerables de la misma zona y catarinas visibles por debajo. Rechaza trayectorias bloqueadas por plataformas. La mira amarilla muestra el punto previsto hasta 7 studs horizontales y 17 verticales. Verde indica alineación horizontal, sin garantizar el golpe.

Al tocar picada se fija el punto previsto, con hasta 240 ms de anticipación del jinete. La ayuda mezcla un 78 % de corrección hacia ese punto. Un giro contrario anula la ayuda. El rival puede esquivar. Sin candidato se baja libremente. Un toque dura hasta 440 ms y mantener prolonga la caída. Aletear, rebotar por un pisotón o aterrizar interrumpe la picada. La cámara acerca el encuadre al punto un 13 % salvo intervención manual. El servidor recibe movimiento y valida los mismos contactos de siempre.

## Mando

Palanca izquierda para moverse, derecha para mirar y R3 para centrar. A o RT aletean y permiten saltar en modo huevo. Mantener A o RT en vuelo permite aleteos automáticos. B o LT hacen picada, RB corre en tierra y X activa el poder. LB y Tab quedan libres. En teclado, pulsa Shift en tierra para correr o en vuelo para bajar. F activa el poder. La ventana de la partida debe tener el foco.

Studio detectó el mando como Gamepad1. En la versión previa, las pulsaciones de A llegaban a InputBegan con gameProcessedEvent activo y el filtro las descartaba. Play reserva los controles del juego mediante ContextActionService con prioridad alta. Los menús y campos de texto conservan la entrada. Los gatillos se activan al 20 % y se liberan al 9 % para evitar repeticiones cerca del umbral. Al desconectar, cancelar o perder foco se limpian las acciones.

## Respuesta de los controles

Play envía dirección y botones hasta 30 veces por segundo y transmite los cambios de picada y toques de aleteo y poder de inmediato. Prediction usa el movimiento de Simulation a 60 pasos por segundo para mostrar la respuesta local. Cada estado incluye el último número de entrada aplicado. El cliente reproduce solo los pasos posteriores, hasta 72, suaviza correcciones menores de tres studs y descarta el historial al entrar o salir del huevo. El servidor resuelve impactos, capturas, poderes obtenidos y puntos. El HUD usa esos resultados.

En la prueba Luau a 60 pasos por segundo, con dirección constante desde reposo, se midió el tiempo hasta el 90 % de velocidad. Para invertir se contó hasta que cambió el signo de la velocidad.

| Movimiento | Antes | Ahora |
| --- | ---: | ---: |
| Aceleración en vuelo | 467 ms | 200 ms |
| Inversión en vuelo al alcanzar el 90 % | 133 ms | 67 ms |
| Aceleración en tierra | 217 ms | 133 ms |

En esa prueba histórica las velocidades eran de 5, 13 y 15 studs/s al caminar, correr y volar. Esa medición precede al ajuste de los bots de RBX-132. La prueba anterior mide física, no latencia de pantalla.

## Medición en Studio · 17 dic 2026

Ver la [auditoría posterior con MicroProfiler y lugar independiente](RENDIMIENTO.md).

En una copia temporal se automatizaron toques desde el suelo, giros, vuelo y picadas. Tres intervalos de 60 s tras 15 s de calentamiento. Studio usó la RTX 5060 Laptop. Ventana de juego de 1094 × 550. Pulsa P en Studio para mostrar la media de FPS y milisegundos por fotograma del último segundo. Mientras esté visible, el medidor escribe la media y el p95 cada 30 s en la salida local de Studio. Se desactiva con la misma tecla.

| Play individual | Fotograma mediano | p95 de fotograma | p95 del código visual |
| --- | ---: | ---: | ---: |
| Antes | 199.8–200.1 ms | 201.8–202.4 ms | 1.9–2.0 ms |
| Con predicción | 200.0–200.1 ms | 201.9 ms | 2.0–2.3 ms |

En las primeras dos corridas con predicción la mediana del primer cambio de altura se registró en el siguiente fotograma (~197 ms). La de la confirmación de aleteo fue de 798–998 ms. El marcador de altura puede activarse por un rebote o por interpolación previa. No equivale a latencia física del botón. La tercera corrida tuvo una pausa larga. La prueba individual usó un historial inicial de 15 pasos. Se amplió a 72 tras reproducir impulsos visuales repetidos con retraso simulado.

La sesión automatizada rondó 5 FPS incluso al retirar la escena y desconectar EggboundFlight (5.75 FPS en 12 s con el servidor y HUD activos). El coste del código visual excluye GPU y trabajo interno del motor. No se aisló la causa del límite. Repetir con la ventana activa y comprobar CPU, GPU y calidad gráfica antes de recortar arte. La [repetición con la Radeon](RENDIMIENTO.md) alcanzó 60 FPS en Studio.

Con dos clientes locales y dos bots se forzó un derribo seguido de captura. Ambos clientes registraron 10 puntos y huevo, luego 15 puntos y Meteorito. Las ventanas de 1094 × 587 registraron estos rangos en tres intervalos de 60 s. Las latencias son medianas por intervalo con diez toques programados, medidas desde el envío de la intención en el script.

| Cliente | FPS | FPS sin escena | p95 de fotograma | Cambio de altura | Confirmación |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 10 | 9.55 | 102–102.4 ms | 97–98 ms | 302–397 ms |
| 2 | 8.5–8.6 | 8.45 | 118.5–129.2 ms | 25–28 ms | 144–147 ms |

Al cierre de cada intervalo, el ping local registrado fue de 3–8 ms y Stats informó 27–33 Kbps de recepción y 0.85–0.92 Kbps de envío. No son medidas de internet. La prueba sin escena duró 12 s por cliente. El muestreo automatizado quedó fuera del lugar jugable.

## Muestra del valle

El tramo de aparición hasta la primera plataforma utiliza madera cálida, tejados rojos, manzanos y cerezos facetados. La plaza y el sendero ocre dejan el centro libre para ver las catarinas. El molino es una referencia visual estática. La vegetación deja libre el paso. El cuerpo del molino sí tiene colisión. La primera plataforma conserva el disco jugable de radio 8 y altura 4. El resto de las plataformas usa copias de GardenPad escaladas según radio y giradas, con altura jugable intacta. Se reutilizan los manzanos, cerezos y matas en la periferia y junto a caminos continuos. La espuma se anima cerca de las cascadas.

La fuente es assets/blender/Valle.blend. Las ocho mallas enlazadas aportan 100 colocaciones de origen. Valley instancia el resto del kit al iniciar. Para regenerar client/ValleyData.luau desde games/roblox ejecutar `blender --background ../../assets/blender/Valle.blend --python-exit-code 1 --python tools/export_valley.py`. Mantener los nombres de malla y los seis dígitos hexadecimales de cada material. Aplicar los modificadores antes de exportar. El cliente crea las plantillas una vez y utiliza el escenario básico si el dispositivo no admite la creación de mallas. [Mediciones](RENDIMIENTO.md#detalle-por-distancia-y-valle).

## Isla principal · RBX-317 a 322

El duelo permanece en el centro. La arena se trasladó a X 140, los cerezos a X −142, las cascadas a Z −186 y el valle de Blender avanzó 56 studs hacia el sur. El portal rojo está en (10, 188) y el verde en (145.5, 56). Desde la fase D se puede salir de la costa en vuelo. Las plataformas y el molino usan las mismas coordenadas para la física y la presentación.

El servidor parte de una de 64 distribuciones. Cada uno de los cuatro caminos dispone de un terreno de jardín y otro de costa. La separación mínima al elegir libremente es de 30 studs. El portal verde vuelve al terreno asignado en la sesión.

## Exploración y caídas · RBX-323 a 332 y 338 a 341

- El mosaico turquesa identifica el duelo y el de terracota el coliseo. Fuera del duelo hay cuatro columnas que suben hacia el noroeste hasta un diamante y otras dos al sureste. Las cinco columnas bajas dan alitas. Los 22 pilares comparten una malla con una alternativa de cilindros y usan las mismas dimensiones que la simulación.
- En alta mar el jinete se hunde hasta 2.8 studs y el huevo hasta 1.7 durante la ventana de rescate de 1.5 s. La cámara se mantiene sobre el agua. Aletear a tiempo permite escapar.

- Al norte, cruza el velo de agua entre las cascadas. La gruta forma una L, con techo a 12 studs, dos pozas, cinco plataformas, luciérnagas, cristales, una cámara con diamante y una salida lateral al este. La cámara se acerca al entrar. La cascada y la lámina azul exterior siguen siendo decorativas.
- Al oeste del bosque, la caldera en (−198, −48) tiene cinco escalas de lava. El diamante está en la orilla norte. Las flechas hacia abajo y el viento indican un gasto de 25 de energía por segundo en el aire, además del coste de vuelo. Descansar permite recargar. No hay controles nuevos.
- Al este, rodea la poza junto a la arena y despega en (254, 0). Siete escalas llevan a Isla Perdida, con 250 studs de diámetro y playa a 141 studs de la costa. El portal verde en (427, −12) vuelve al nido. Entra en la gruta por (506, 43) y cruza los lagos hasta el cristal en (590, −18). La primera visita otorga 50 puntos, recarga y adorno del nido. El retorno lateral está al este.
- La cuadrícula de colisiones y las rutas se inicializan con Sim.configure antes de construir el mundo cliente o servidor. La superficie del mar queda 8 studs bajo el terreno. Hay margen para remontar. Al tocar agua, pulsa aleteo o brinco en 1.5 s para salir. El primer contacto con lava produce un rebote. Otro en menos de 2 s causa derrota. El límite de emergencia es de 680 studs.
- El jinete o huevo desaparece durante una transición de 1.5 s y conserva los puntos. Tras una caída ambiental regresa como jinete con su poder, energía de vuelo completa y 2 s de protección. Se usa el último suelo firme guardado lejos del borde o el centro de una escala visitada. Los encuentros activos devuelven al jugador a su zona. Los bots evitan el peligro y vuelven a su arena. Una catarina en agua se retira 3 s sin premio. Un empujón de poder en los últimos 2 s da 3 puntos una sola vez si la misma identidad sigue en la plaza, sin transferir poderes.

## Hogar y progreso

### Mi nido · RBX-407 a 409

Antes de jugar, abre Mi nido para recorrer los terrenos libres y probar un adorno. Aplicar confirma ambos cambios. Volver descarta la vista previa. La construcción sigue usando un botón en casa. Se limita la mudanza al inicio para evitar teletransportes durante las partidas.

El servidor conserva el favorito por cuenta. Si alguien ya vive ahí, se usa otro terreno esa partida. Cambiar solo la decoración conserva el favorito. Elegir otro lugar libre lo reemplaza. Si dos personas confirman el mismo lugar, la primera conserva el terreno y la segunda puede volver a elegir. Los bots no reservan terreno.

Sin adorno, girasol desde el inicio, farol al construir el nivel 2 y estrella al encontrar el cristal ancestral. Son opciones visuales sin coste ni ventajas. El cristal de la expedición sigue siendo un trofeo independiente.

Cada plaza humana dispone de un nido en el jardín. El jugador comienza ahí y vuelve con el portal verde. Una captura conserva la reaparición dentro de la zona de combate. Al descansar en su propio nido, el jinete se sienta y recupera el vuelo y los cinco usos. Descansar nunca otorga el multiplicador de diamante.

| Nivel | Puntos históricos requeridos | Apariencia |
|---|---:|---|
| 1 | 0 | Ramitas |
| 2 | 100 | Flores y cojín |
| 3 | 500 | Casita con bandera |

Al alcanzar el umbral se ilumina el nido. En casa, con la mejora disponible, mantener X, F o el botón táctil Nido durante un segundo construye un nivel. Soltar o salir cancela el avance. Cada mejora requiere otra pulsación. Se conservan todos los puntos. La clasificación usa únicamente lo ganado en la sesión.

El letrero local muestra el progreso hacia la siguiente mejora. Los visitantes ven el nombre de su dueño. El color se asigna por plaza. El nido es decorativo y permite despegar en cualquier nivel. Se oculta a más de 85 studs. El servidor verifica propiedad, radio de 2.35 studs, contacto con el suelo y velocidad horizontal de hasta un stud por segundo. Tras 45 pasos quieto se llenan ambas barras. Se transmite la intención de mantener el botón con Flight y se cancela ante pérdida de foco o entrada obsoleta. El servidor valida 60 pasos de construcción.

### Datos y pruebas locales

Match usa Profiles por UserId. En Studio el perfil vive en la memoria del servidor local, incluso al reconectar dentro del mismo servidor. Detener la prueba lo elimina. En servidores publicados el adaptador usa DataStoreService con la colección EggboundHome_v1. No se han realizado escrituras en línea.

RBX-396 a 409. El perfil se reserva antes de jugar. Solo la sesión propietaria puede guardar y liberar la reserva. Los puntos de sesión se acumulan por diferencia y los descubrimientos se unen. El nivel del nido y el mejor combo nunca bajan. Al volver se restauran los ajustes y las pistas aprendidas. El marcador, el poder equipado, las barras y los tiempos de reaparición siguen siendo de sesión.

El perfil v1 incorpora `favorite` (1 a 8) y `decor` (0 a 4). Para perfiles anteriores, el primer terreno libre asignado pasa a ser el favorito y se empieza sin adorno. Solo el propietario recibe la preferencia. El campo público `site` indica dónde está realmente el nido. Aplicar confirma el cambio en el servidor y usa el ciclo de guardado existente.

<details>
<summary>RBX-442 · Secreto del noroeste (spoilers)</summary>

Al pie de la montaña, aterrizar en los brotes de uno, dos y tres tallos en (-103, -82), (-112, -87) y (-94, -87). Cada paso admite 24 s. Repetir el último mantiene el progreso. Equivocarse reinicia la secuencia. Se puede alternar entre personas. Caminar, los bots y los huevos no activan las piedras.

El servidor publica los cambios en Flight.Harvest. Cero indica reposo, 1 y 2 son avances, un valor negativo indica el paso inicial con signo invertido y 3 indica descanso de 45 s. La reina emerge durante 2 s y baila 20 s. La pequeña imita, tropieza y se levanta. El título funciona sin sonido. Solo Studio carga la voz española local de content/sounds/Eggbound-Amanda.wav. Conservar la copia de outputs si cambia la versión de Studio.

Participantes y espectadores activos a 55 studs del centro (-103, -98) desbloquean el bit 16 de discovered, incluso si llegan durante la fiesta. El adorno 4 solo se equipa automáticamente al descubrirlo sin otro elegido. Las coronas temporales son visuales. Sin puntos ni cambios al combate. Studio usa perfiles temporales.

</details>

La ayuda queda disponible desde el menú. El jugador ve su progreso histórico al regresar. Los demás ven su nido y su adorno. Cada visitante puede recoger los tesoros de exploración sin esperar a sus amigas. El cristal ancestral da 5 puntos más un bono único de 45. El piloto entre servidores requiere autorización aparte.

#### Contrato de guardado local y publicado

- Profiles usa la clave `user_<UserId>` y conserva la versión 1. Una operación UpdateAsync reserva la cuenta por 150 s. Si sigue activa, otro ingreso espera en el menú. El servidor renueva a los 90 s sin cambios o guarda a los 45 s si hay cambios. La mejora y el primer cristal adelantan el guardado al siguiente ciclo de un segundo. Se conservan 12 recibos para reintentos. Una escritura de otra sesión no puede reemplazar al propietario actual.
- Si falla la carga, se permite leer Cómo jugar. Se reintenta con espera creciente. Durante la partida el marcador muestra Guardado pendiente. Se suspenden las acciones si faltan 5 s para vencer la reserva sin renovar. Si ya hay otro propietario se pide volver a entrar. Al salir se reintenta durante unos 90 s mientras el servidor siga vivo. Al cerrar se espera hasta 25 s. Un cierre forzado o una caída prolongada puede perder cambios sin confirmar.
- `prefs` codifica volumen de música y efectos con tres niveles cada uno, vibración y cámara automática. `learned` registra movimiento, carrera, aleteo, picada, poder, altura, catarina y cámara. `best` es el mayor combo y `played` registra que se inició una partida. Los perfiles anteriores conservan sus logros y reciben ajustes iniciales. La primera partida invita a explorar y pisar catarinas. Al volver se muestra el progreso hacia la siguiente mejora. Si hay espacio, una segunda línea indica la meta inicial de 100 puntos o el récord, los poderes y el cristal del jugador que regresa.
- Profile admite preferencias, pistas y solicitudes de terreno y adorno antes de jugar. El selector omite terrenos ocupados y adornos bloqueados. Usa izquierda y derecha o toca la opción para cambiar. Flight mantiene la replicación a 20 envíos por segundo, comparte los datos visibles del jinete e incluye los datos personales solo para su dueño al cambiar. El servidor controla puntuación, combo, nido y descubrimientos.

## Captura y visibilidad

Scene filtra obstáculos cercanos y prueba líneas desde el cuerpo y la cabeza hasta la cámara. Las mallas de Blender comparten la geometría renderizada para [RaycastLocal](https://create.roblox.com/docs/reference/engine/classes/EditableMesh#RaycastLocal). Las primitivas usan consultas locales limitadas al grupo visible. Una isla por debajo de ambos extremos permanece opaca. El contacto físico y la mira por sí solos nunca activan la transparencia. La transición tarda unos 120 ms en ocultar, espera 45 ms al despejarse y tarda unos 160 ms en restaurar.

El pisotón inicia el modo huevo. La derrota comienza solo si otro jinete captura ese huevo. El servidor entrega la recompensa una vez al captor. Durante 150 pasos la víctima queda fuera de los contactos, los recursos y las decisiones de combate. Los demás siguen jugando. Escapar conserva la eclosión normal.

| Tiempo desde la captura | Presentación |
|---|---|
| 0–0.075 s | Impacto local y sonido de mordida |
| 0.075–0.395 s | El huevo se comprime y se absorbe |
| 0.395–1.65 s | Plano del lugar de la captura con nombre del rival |
| 1.65–2.15 s | Transición a la zona de reaparición |
| 2.15–2.50 s | Vuelve el jinete y despliega las alas |
| Desde 2.50 s | Control y dos segundos de protección |

## HUD y picada táctil · RBX-410 a 420 y 431 a 436

El ala indica vuelo continuo y los cinco cristales representan usos completos. La exploración muestra los puntos, el combate añade el rango y cerca del nido aparece el progreso. Guardado pendiente tiene prioridad sobre el progreso. Los controles táctiles reutilizan el icono equipado y las pistas aprendidas. Picada manual sigue disponible.

Un toque breve (hasta 240 ms) sobre un rival o catarina visible, debajo y al alcance, fija la dirección inicial. Arrastrar la cámara, usar la palanca, tocar un botón o mantener el dedo no lanza el ataque. La intención de movimiento viaja por Flight. No se envían objetivos, golpes ni premios desde el cliente. Los huevos siguen exigiendo persecución. El servidor resuelve los contactos con las reglas normales.

### Claridad en partida · RBX-421 a 426

Una sola banda superior prioriza riesgos, recuperación y modo huevo. La elección de poder ocupa dos botones sin caducidad. Durante la elección se omiten las pistas y premios secundarios. El primer poder entra directamente. El marcador concentra las ganancias y el combo. El huevo visible más cercano indica seguimiento o captura con su icono de poder. Los objetivos de picada conservan las esquinas y la mira. Las pistas dependen de la acción disponible y del progreso aprendido. Sin cambios a reglas, red ni guardado.

### Menús · RBX-427 a 430

Inicio prioriza Jugar y la siguiente meta del nido. Mi nido permite recorrer terrenos libres y adornos desbloqueados. Los cambios son una vista previa hasta aplicar y recibir confirmación del servidor. Volver descarta el borrador. La ayuda se adapta al último dispositivo y también se abre desde ajustes durante la partida, que sigue activa. Los botones se reutilizan y el menú se distribuye al cambiar de pantalla o resolución. Se conservan preferencias, contratos de red y guardado actuales. Con teclado se usan flechas, Enter y Retroceso. Con mando se usan cruceta, A y B. Tab o Y abre ajustes durante la partida cuando no hay una elección de poder que consuma Y. En pantalla táctil se usa el engrane.

### Estabilización local · RBX-437 a 441

Servidor y cuatro procesos cliente en una PC conectada a corriente. Separar carga inicial, ventana activa, ventanas de fondo, salida y nueva conexión. Comparar el mismo paso de simulación en las cuatro vistas. Medir intervalos, memoria e instancias en ventanas repetidas con carga comparable. Objetivo de 60 FPS en primer plano, 60 pasos/s de simulación y 20 entregas/s por cliente. Las sondas y las entradas programadas solo se incorporan a la copia temporal. Studio conserva perfiles en memoria. Las pruebas con cuentas y dispositivos independientes siguen fuera del alcance local.

La sesión se identifica por el jugador conectado y su jinete actual. Al salir, el servidor entrega la plaza a un bot nuevo, elimina la meta de recogida y limpia controles, límites de entrada y caché de replicación. El descanso que concede la IA después de transformar al jugador en huevo se asocia al jinete por referencia débil. Las decisiones de otros bots ignoran al ocupante antiguo. Los paquetes de movimiento y los eventos de salida deben corresponder al objeto Player de la conexión vigente.

## Paisaje local · RBX-443 a 466

Tras el piloto se eligió Terrain y se retiraron los planos de Blender. El exportador de Valle conserva las flores y excluye las cuchillas de hierba. Rojo configura Decoration y GrassLength 0.11. Landscape escribe una vez por cliente sobre Terrain vacío. La cuadrícula de 4 studs cubre ambas islas, con ruido determinista y exclusiones derivadas de rutas, sitios y Meadow. La cubierta se limita al suelo llano. En las lomas y plataformas se conserva el acabado de los modelos.

El mar llega a −8 y las cinco pozas a 0. Routes define las colisiones del servidor y la predicción. ShoreMesh abre los huecos en las superficies visuales con bandas de triángulos y paredes interiores. Si falta presupuesto para mallas, se conservan suelo y señales circulares de peligro. Los fondos y la iluminación distinguen las cuevas. El arroyo exterior de la cascada es transitable y decorativo.

Expedition reutiliza emisores cercanos, siete respiraderos y espuma. Actualiza efectos a 10 Hz y comprueba nivel gráfico cada medio segundo. Niveles manuales 1 a 3 reducen espuma de 78 a 40 studs, respiraderos de 64 a 38 y partículas de 72 a 42. Automático conserva los radios normales. El cliente no replica geometría ni envía eventos ambientales. Para validar, revisar el jardín, el cruce a Isla Perdida, ambas grutas, el retorno del portal y la caldera. Comparar con las muestras de RENDIMIENTO.md.
