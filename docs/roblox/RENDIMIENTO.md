# Auditoría de rendimiento de Eggbound · 17 dic 2026

## 18 dic · Interfaz táctil e identidad

Simulador de Studio en PC con sondas temporales en intervalos de 10 s. El perfil iPhone XR dio 60.0 FPS en jardín y arena con p95 de 18.7–19.3 ms. Tras ajustar el anclaje de las etiquetas, el perfil iPad Pro 4:3 con tres rivales cercanos dio 59.6 y 60.0 FPS con p95 de 18.6 y 18.7 ms. En PC se midieron 60.0 FPS y 19.0 ms. Las primeras ventanas con carga dieron 43–44 FPS. Se comprobó movimiento, cámara, aleteo, poder, cambio de volumen, interfaz de huevo y teclado. El último ajuste de colores y la captura directa del centro de la palanca se validaron por compilación. Pendientes multitáctil físico, cambio con mando, nombres entre cuentas y rendimiento móvil real.

## 18 dic · Alimentación y cuatro clientes

Studio 0.751.0.7511598 con RTX 5060 Laptop. Siete tramos de 10 s, descartando los primeros 2 s de cada tramo. Con batería se midieron 5 FPS incluso al ocultar la isla. Tras conectar la corriente y abrir otra sesión en la misma GPU, el jardín dio 56.4 FPS al inicio y 60.0 al volver. La arena dio 60.1 FPS y Flight volvió a 20 entregas/s. La alimentación es una pista, no se aisló el efecto del reinicio de Studio. Conservar el arte y comprobar alimentación y foco al repetir.

FlightState omite campos iguales a los de Sim.new(1,0). Cada paquete contiene las cuatro plazas y la máscara completa de recursos. El cliente reconstruye desde una copia nueva de los valores iniciales. Mantener escalares inicializados y no borrar claves del estado base con nil. El control de Luau verifica igualdad en ambos sentidos. No se requiere historial de paquetes ni cambios de controles, guardado o servicios.

Prueba local con cuatro clientes en el jardín. Se alternaron dos veces 15 s de estado completo y 15 s de estado compacto con el mismo servidor. En la ventana activa, Stats.DataReceiveKbps pasó de 70.57 y 70.64 a 16.29 y 16.11. Es tráfico total recibido en reposo. La ventana activa dio 59.9–60.0 FPS con el formato compacto, las de fondo rondaron 15 FPS y las cuatro recibieron unas 20 entregas/s. En Luau, 108 000 pasos con rotación de plazas devolvieron los mismos valores en 36 000 mensajes. Se enviaron 3 497 751 de 8 784 000 campos de jinete. El número de campos no mide bytes.

Durante 30 min se mantuvieron cuatro clientes locales en una copia instrumentada. Tras el primer minuto, la IA controló las cuatro plazas para generar combate. Aproximadamente 20 entregas/s por cliente. En la primera ventana de 30 s de combate el cliente activo dio 60.0 FPS y 21.0 ms de p95. Hubo cambios de foco y periodos con todas las ventanas a 15 FPS. No se verificaron 60 FPS continuos ni dispositivos físicos.

El servidor mantuvo 60 881 instancias. Stats registró 602, 575 y 585 MB aproximadamente en los minutos 6, 20 y 30. Hubo variaciones en clientes sin crecimiento sostenido. Al cerrar un cliente, su plaza volvió a bot, el servidor bajó a 60 631 instancias y los tres restantes confirmaron tres humanos a unas 20 entregas/s. Falta validar reingreso real y red externa. Una prueba local no descarta fugas en otras condiciones.

## Repetición local tras el ajuste de predicción

Se abrió Eggbound-Agil.rbxlx en otra instancia de Studio (SHA-256 de la compilación 6B00AA0411395D092B56F5C0B1D71D0642F5DC661E5F601C9DFBEB0B222EE25D). Direct3D registró AMD Radeon 780M y el equipo funcionaba con batería. Calidad automática, simulación de red en cero. Con isla, bots y una ráfaga de aleteos, el medidor P registró tres ventanas consecutivas de 30 s a 60.0 FPS con p95 de 18.2, 18.2 y 18.0 ms. Son intervalos de render del cliente, no latencia del mando. Cambiaron la instancia, el adaptador y la compilación. Para aislar la GPU, repetir con el mismo binario y alimentación constante en ambos adaptadores.

Se corrigió un adelanto acumulativo al pulsar aleteo o poder por encima de 60 FPS. Ahora solo se anticipa un paso y la entrada se conserva hasta procesarla. La prueba sintética de ráfagas a 30, 60, 120, 144 y 240 FPS mantuvo 60 pasos por segundo. Este fallo no explica los 5 FPS del lugar vacío.

**Diagnóstico inicial.** La sesión de Studio entrega una imagen cada 200 ms incluso en un lugar vacío independiente. El mayor tiempo observado está en la presentación del fotograma. Confirmar fuera del entorno de automatización antes de invertir en arte, cambiar servidores o reescribir física. Hay además un riesgo de probar una compilación anterior.

## Qué se ejecutó

- Revisión de `ca5e272` en `fase-1-arena`. Rojo regeneró el mismo SHA-256 que `Eggbound-Agil.rbxlx`. El archivo que estaba abierto al iniciar, `Eggbound-Roblox.rbxlx`, carecía de Prediction y limitaba el tiempo del servidor a 150 ms por actualización. No sabemos cuál se usó para cada partida anterior.
- Play local, RTX 5060 Laptop, Direct3D 11, cámara fija, un jugador y tres bots. Copia temporal con 6 s de calentamiento y 2 s de estabilización por fase. Una muestra de 12 s por fase, unos 60 fotogramas. Sin eventos de cambio de foco durante esas ventanas. La vista inicial midió 810 × 550 mientras Studio reorganizaba sus paneles. En juego se observó 1094 × 550. Calidad automática o manual sin verificar.
- Se midió intervalo entre fotogramas, tiempo del callback de EggboundFlight, tráfico y geometría vía [Stats](https://create.roblox.com/docs/reference/engine/classes/Stats). p95 indica el umbral bajo el que cae el 95 % de las muestras. Los triángulos son la mediana de lo que se veía, no el tamaño total de los modelos.

| Fase | FPS | Mediana ms | p95 ms | p95 del callback ms | Triángulos | Mensajes enviados / recibidos |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Completo | 5.00 | 200.13 | 201.88 | 2.480 | 109036 | 61 / 60 |
| Sin actualizar jinetes | 5.00 | 200.14 | 202.41 | 0.332 | 83524 | 61 / 59 |
| Además se ocultaron jinetes y huevos | 5.00 | 200.21 | 201.60 | 0.381 | 66484 | 61 / 59 |
| Sin escena, lógica y animación activas | 5.00 | 200.24 | 203.87 | 0.797 | 28 | 61 / 60 |
| Sin escena, HUD, simulación ni mensajes del juego | 5.00 | 199.95 | 201.91 | — | 28 | 0 / 0 |
| Escena restaurada, sin mensajes de juego | 5.00 | 199.74 | 202.99 | 1.625 | 127276 | 0 / 0 |
| Completo otra vez | 5.00 | 200.18 | 203.36 | 2.007 | 124696 | 61 / 60 |

La prueba sin mensajes mantiene el último estado local y cambia la carga de reconciliación. Las fases de ocultación y congelación no son comparaciones puras de GPU. Los bots cambian de posición y de estado. La instrumentación temporal no se incluye en el juego.

## Diagnóstico por prioridad

**P0 · Presentación de la ventana.** En una captura detallada del [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler), el hilo principal pasó 193.15 ms en `Perform/Present` de un fotograma de unos 205 ms. Es una captura puntual, no un promedio. La categoría identifica en qué fase se consume el intervalo. No demuestra saturación de CPU o GPU. [Roblox distingue las esperas de render](https://create.roblox.com/docs/performance-optimization/microprofiler/tag-table) y [Microsoft documenta esperas en Present](https://learn.microsoft.com/en-us/windows/win32/api/dxgi/nf-dxgi-idxgiswapchain-present). No se aisló un controlador ni una configuración concreta.

**Control independiente.** Un segundo lugar con cámara, medidor y carga de avatares deshabilitada, sin módulos de Eggbound, dio 5.00–5.01 FPS en tres intervalos de cinco segundos con 37 triángulos. Al cubrir la ventana con otro Studio se registraron cuatro intervalos de 8.57–8.58 FPS y al recuperar el foco volvió a 5.00. Se excluyeron transiciones. Foco y visibilidad cambiaron juntos. Evitar atribuir la diferencia entre las pruebas anteriores de uno y dos clientes al número de jugadores.

| Medianas de Stats en unidades originales | RenderCPUFrameTime | RenderGPUFrameTime |
| --- | ---: | ---: |
| Completo | 0.197320 | 0.000514 |
| Sin escena ni lógica activa | 0.198414 | 0.000235 |
| Lugar independiente al frente, primer intervalo | 0.196977 | 0.000267 |

**P1 · Controles y cámara.** [Play](../../games/roblox/src/client/Play.client.luau#L206) lee las intenciones y envía mensajes desde el render. A 5 FPS una pulsación puede esperar casi 200 ms hasta el próximo fotograma. Dos toques dentro del mismo intervalo se fusionan en un booleano. El mismo riesgo existe al recibir varios mensajes antes de un paso del servidor. En [Simulation](../../games/roblox/src/shared/Simulation.luau#L148) los 195 ms entre pulsaciones y los 330 ms al mantener son reglas intencionales.

El primer fotograma tras un toque adelanta 12 pasos de física a 5 FPS y uno a 60 FPS. En Luau desde reposo fueron 1.43 y 0.16 studs de altura. Eso explica el salto visual. Los parámetros de seguimiento de cámara también cambian su efecto perceptible al haber pocos fotogramas. El nuevo control no puede mostrar posiciones intermedias si la pantalla no se actualiza. La versión antigua solo simula 150 de cada 200 ms con ese ritmo de servidor. La actual admite 250 ms.

**P1 · Servidor y red.** En [Match](../../games/roblox/src/server/Match.server.luau#L58) se midieron 25 actualizaciones, 300 pasos y 25 envíos en cinco segundos. La simulación sí alcanzó 60 pasos/s. El trabajo del callback rondó 0.2–0.3 ms por actualización. El envío de estados se agrupa en un solo mensaje por Heartbeat y aquí llegó a 5 Hz en vez de los 20 Hz objetivo. Aumentar el objetivo de red no supera este límite. Se envían cuatro tablas de 34 campos. Tras suspender Flight, DataReceiveKbps bajó de 9.3 a 0.3 sin mejora de FPS. No se probó internet ni un servidor publicado. [Diferencias entre Studio y cliente-servidor](https://create.roblox.com/docs/projects/client-server).

**Persistencia descartada.** Ningún script incluido por [Rojo](../../games/roblox/default.project.json) utiliza DataStoreService, MemoryStoreService, HttpService, Firebase ni Supabase. Flight es el único RemoteEvent propio de la compilación. La web archivada no se carga.

**P2 · Arte y memoria.** En el arranque se contaron 560 piezas en Isla Corona, 59 por jinete principal. [Scene](../../games/roblox/src/client/Scene.luau#L189) mueve seis grupos por jinete, hasta 24 PivotTo por fotograma con cuatro jinetes. Las piezas son locales, ancladas y sin colisión física. Ocultar la escena redujo los triángulos un 99.97 % sin aumentar los FPS. El tiempo del callback de render bajó al omitir las actualizaciones de los modelos. Es una oportunidad secundaria si un dispositivo más modesto supera su presupuesto. La memoria de Luau observada durante estas ventanas cortas no permite descartar fugas de largo plazo.

**P2 · Predicción.** [Prediction](../../games/roblox/src/client/Prediction.luau#L35) conserva 72 pasos y reproduce órdenes sin confirmar. Bajo carga normal las pruebas de Luau pasan. En una prueba sintética extrema, enviar un toque en cada fotograma a 120 FPS durante un segundo produjo 120 pasos locales frente a 60 esperados. Forzar un paso con presupuesto insuficiente puede dejar saldo negativo. No reproduce el límite de 5 FPS. Conviene cubrir ráfagas y desacoplar confirmación visual de avance de tiempo antes de cambiar la red.

## Siguiente prueba decisiva

1. Usar una única compilación identificable del mismo commit y verificar la tecla P. Medir 30 s con la ventana activa directamente en la pantalla física, sin sesión automatizada, primero en un lugar vacío y después en el juego, con el mismo tamaño de ventana. Registrar FPS, p95, calidad y Present.
2. Si el lugar vacío también es lento, aislar de uno en uno el modo de pantalla, la sincronización y el perfil de energía o controlador. Studio mostraba una actualización pendiente. No se cambió ninguna preferencia ni se instaló la actualización. Si la prueba directa es rápida, comparar con la automatizada y conservar el arte.
3. Si solo el juego es lento, repetir el perfil con el entorno ya estable y priorizar el coste dominante. Para probar el cliente Roblox fuera de Studio con una experiencia privada se requiere autorización de publicación. Hasta entonces siguen pendientes rendimiento real del cliente, móvil y latencia de internet.

## Isla Corona · RBX-114 a RBX-117

Compilación local Eggbound-Isla.rbxlx, SHA-256 62EC1848E4471FF78C0D89BCC31884D17F4A43664DF2CCD74EE78F467759681C. Studio local, ventana de juego de aproximadamente 1094 × 550, Direct3D 11, RTX 5060 Laptop, un jugador y tres bots. El medidor de Studio con P tomó tres ventanas consecutivas. Se observaron vuelo, aterrizaje y modo huevo. Comparar con cautela con la referencia anterior tomada en Radeon 780M.

| Intervalo | FPS medios | p95 del fotograma |
| --- | ---: | ---: |
| 0–30 s | 59.9 | 18.0 ms |
| 30–60 s | 60.0 | 18.0 ms |
| 60–90 s | 60.0 | 18.0 ms |

En una copia previa de prueba, cada vista alternó Tornado, Meteorito y Dash cada 3 s, con ráfagas de recompensa cada 2 s y cuatro aleteos por segundo. Esa carga sintética dio 60.0 FPS y p95 de 18.1 ms en 30 s. Después se ajustaron el color, las estelas y la onda de impacto, se bajaron las rocas y se corrigió la visibilidad cerca de los árboles. La compilación final no incluye la secuencia sintética. Queda pendiente medir en móvil y con varios clientes.

## Jinetes de Blender · RBX-118

Eggbound-Alba.rbxlx, SHA-256 F36621291EEA28EDAB24D1CC02F87B09D89D0035BD298CD28649FA2EB29E2DE0. La segunda exportación con Blender 5.3.1 y compilación con Rojo reprodujo ese hash. Studio local con RTX 5060 Laptop, vista aproximada de 1094 × 550, un jugador y tres bots. Antes de medir se comprobó el mensaje de nueve plantillas de Blender y se observaron las formas de los cuatro jinetes en vuelo.

Mantener todas las mallas intermedias editables agotó el presupuesto durante la primera prueba. Se corrigió pasando cada una a tamaño fijo y destruyendo la intermedia antes de crear la siguiente. La vista alternativa se activó en el primer intento y se excluyó de las mediciones.

| Ventana | FPS medios | p95 del fotograma |
| --- | ---: | ---: |
| 0–30 s | 59.9 | 18.1 ms |
| 30–60 s | 60.0 | 18.0 ms |
| 60–90 s | 60.0 | 17.9 ms |

Los promedios coinciden con los de RBX-114 a RBX-117. La prueba local no incluye el tiempo de arranque, dispositivos móviles ni una experiencia publicada.

## Bots y fijación manual

Medición histórica previa a la picada asistida. RBX-129 a RBX-136. Comparación con 43fc2e9 en Luau, 7200 pasos por escenario. Se cuenta como repetición otro rebote de la misma pareja en un segundo. Las picadas preparadas cuentan entradas al estado de ataque y derribos registrados durante ese estado.

| Escenario | Rebotes repetidos antes | Ahora | Picadas acertadas |
| --- | ---: | ---: | ---: |
| Cuatro bots | 194 | 0 | 12 de 29 |
| Jugador quieto | 215 | 4 | 15 de 31 |
| Jugador con ruta programada | 137 | 0 | 8 de 18 |

Los rebotes repetidos bajaron 99.3 %. La IA acertó 35 de 78 picadas (44.9 %). Son escenarios sintéticos. En el segundo, el jugador recibió seis derribos en dos minutos y en el tercero recibió tres. Conviene probar la dificultad con jugadores principiantes.

Studio local con un cliente y tres bots, después del arranque. En cinco ventanas consecutivas de 30 s se registraron 59.9, 60.0, 60.0, 60.0 y 60.0 FPS, con p95 de 18.2 a 18.4 ms. La sesión incluyó vuelo, fijación y cambio con teclado, además de periodos sin objetivo. El seguimiento se calcula en el cliente y conserva el formato y frecuencia de entrada. Falta probar LB y el cambio lateral en mando físico. Las pruebas multicliente y en equipo modesto siguen en RBX-120.

La sexta ventana registró 39.7 FPS y p95 de 67.2 ms. Studio registró dos pérdidas de foco y activó el límite de renderizado durante 10.35 s en total. La siguiente ventana volvió a 59.9 FPS y p95 de 18.2 ms. Revisar RenderSchedulerState al comparar corridas.

## Modo huevo · RBX-137 a RBX-141

Studio local, un cliente y tres bots en una copia temporal. Se forzó la transformación de los cuatro jinetes cada 7.5 s y se alternaron capturas y escapes. Dos ventanas seguidas de 30 s dieron 60.0 FPS y p95 de 18.3 ms en ambas. Se observaron la gota, la grieta y el brillo, y se registraron ambas salidas. Quedó pendiente revisar en detalle el instante de dispersión de los fragmentos y escuchar el sonido. La versión jugable no contiene la secuencia forzada.

La malla del huevo y la gota se generan una vez y se clonan por jinete. El cliente reutiliza segmentos de grieta, fragmentos y emisores. Se usan los datos de edad y escapes existentes sin modificar la frecuencia de red.

## Primer vuelo

RBX-142 a RBX-151. Studio local, un cliente y tres bots. Un recorrido con entradas programadas en una copia temporal pasó junto a las catarinas, aterrizó a 4 y 8 studs, entró al portal y salió del combate. La ventana de 30 s dio 59.9 FPS y p95 de 18.6 ms. Tras corregir el terreno y la posición de las pistas, dos ventanas de 30 s en el inicio dieron 60.0 FPS y p95 de 18.3 ms. Con el último ajuste del instructor y el letrero se repitió la medición inicial durante 30 s con 60.0 FPS y p95 de 18.3 ms.

Luau verificó protección, entrada al portal con predicción y límites de los bots. En dos escenarios de 120 s con jugador quieto, el duelo registró cinco derribos y tres escapes del jugador, y la arena siete derribos y cero escapes. Es una referencia para ajustar la presión. Quedan por evaluar el aprendizaje con principiantes, el mando físico y el rendimiento multicliente.

## Detalle por distancia y valle

Pruebas locales en Studio, un cliente y tres bots. Mismo trayecto de 30 s tras cuatro segundos de calentamiento desde el primer fotograma jugable. El guion parte del valle, pasa por las catarinas, aterriza en las dos primeras plataformas, vuelve al portal y entra a la arena. Los tiempos de jinetes miden el bucle local completo. Sim.step incluye la IA, los contactos y los recursos. CPU y GPU son medianas de RenderCPUFrameTime y RenderGPUFrameTime de Stats cada seis fotogramas, en sus unidades originales.

| Variante | FPS | Fotograma mediana / p95 ms | Jinetes mediana / p95 ms | Sim.step media ms | CPU | GPU |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1d5a722 | 59.87 | 16.64 / 18.52 | 0.735 / 1.415 | 0.080 | 0.007319 | 0.000359 |
| Fase A | 60.00 | 16.66 / 18.64 | 0.251 / 0.885 | 0.078 | 0.007193 | 0.000315 |
| Fase A + valle | 60.00 | 16.65 / 18.58 | 0.258 / 0.919 | 0.084 | 0.007299 | 0.000313 |

El gasto de actualizar los jinetes bajó en este recorrido. El p95 del fotograma completo quedó parecido. Como el paso completo del servidor tomó unos 0.08 ms, se conservan IA y puntuación en zonas sin jugadores. No se alteran la frecuencia de red ni la simulación de otros clientes.

El jinete local y el candidato de la mira mantienen detalle completo. Para rivales se usan 40, 80 y 120 studs, con márgenes de salida de 5, 6 y 9. Se pasa de cada fotograma a 20 Hz con efectos reducidos, a 8 Hz con pose rígida y finalmente a ocultación. Al volver se limpia el historial de estelas y eventos. La vegetación en celdas de 32 studs se evalúa cada 0.2 s o al saltar de región. Los suelos y plataformas mantienen su colisión original.

La medición del valle incluye el molino ajustado y la plaza de salida, antes de desplazar un cerezo junto a la plataforma. Con el arte nuevo la mediana del bucle de jinetes bajó aproximadamente un 65 % frente a la base. Las cifras excluyen la generación inicial de mallas. Falta verificar en móviles y con varios clientes.

## Controles directos · RBX-174

Play local del 17 de diciembre de 2026. Dos muestras de 30 s en una copia temporal con un jugador y bots. Se inyectaron pulsaciones en el controlador local y se prepararon posiciones en el servidor. X mantenido produjo un único uso, el diamante mejoró el segundo y un toque de B sobre una catarina recuperó el quinto segmento. La mayor parte del intervalo transcurrió en el jardín en reposo. Primera muestra de 59.87 FPS con p95 de 18.55 ms. Tras ajustar el rebote, 60.00 FPS y 18.70 ms. No mide el peor caso de la arena ni la latencia del mando físico.

En la segunda prueba también se ejecutaron Targeting y Simulation con dos jinetes en posiciones controladas. Hubo derribo contra el objetivo quieto y el rebote interrumpió la picada. Correr después de iniciarse la caída evitó el golpe. Mover el atacante en sentido contrario también lo evitó.

## Cámara y rutas · RBX-183 y RBX-191

17 de diciembre de 2026. Play individual en copia temporal con tres bots. Recorrido de 30 s con posiciones preparadas, vuelo y carrera en la arena y el norte. Se registró la atenuación del borde que fallaba en la plataforma de (-17, 8, 2) y ambos cruces de portal a 6 studs. Primera medición de 59.84 FPS con p95 de 18.45 ms. Tras activar el aleteo de alas y ajustar las rutas, 60.00 FPS y 19.11 ms en el percentil 95. Es una muestra local con saltos entre zonas. Quedan por medir varios clientes y equipos de menor rendimiento.

Se mantienen 94 pares de alas, 11 diamantes y 18 catarinas. Se trasladaron 16 pares de los radios genéricos a subidas y conexiones. El muestreo de posiciones iniciales detectó un recurso en basalto, otro próximo a una plataforma y dos demasiado juntos. Se corrigieron los tres casos. Luau prueba 64 accesos aéreos (dos portales, cuatro plazas y ocho direcciones), predicción, bloqueos, rebote lateral y excepciones.

## Hogar y mapa · RBX-165 y RBX-194

17 de diciembre de 2026. En Studio se probaron dos recorridos preparados de 30 segundos, cada uno con un cliente y tres bots. Se mostraron además tres casitas de prueba para simular cuatro nidos visibles en el jardín. Se inyectaron 500 puntos, dos pulsaciones largas de X y posiciones de paso por plataformas, arena, retorno y cascadas. Se observaron niveles 1, 2 y 3 sin consumo de poder. Primer pase de 60.00 FPS con p95 de 19.09 ms. Con las proporciones finales y los letreros actualizados se midieron 60.00 FPS con p95 de 19.20 ms. El lugar de juego excluye las ayudas de prueba.

En el lugar limpio con servidor y dos clientes locales se verificaron las posiciones, el nombre del vecino y el progreso personal en cero. En el jardín, cada ventana en primer plano midió 60.0 FPS durante 30 segundos, con p95 de 18.9 y 18.6 ms. La segunda ventana registró 16.2 FPS antes de recibir el foco. El intervalo de la primera que incluyó el cambio de foco dio 23.3 FPS. Las muestras dependen de qué ventana esté activa. No garantizan 60 FPS constantes ni predicen el rendimiento en otros dispositivos.

Las pruebas Luau verifican umbrales, cancelación, recuperación, propiedad y guardado con almacén simulado, incluyendo reconexión en otra plaza y respuesta perdida. Queda pendiente validar el servicio real tras autorizar la publicación de prueba.

## RBX-203 · Captura y visibilidad · 17 dic 2026

Studio local con una copia temporal instrumentada. Al aterrizar y rozar el costado de la isla, la transparencia local quedó en 0. Con la isla entre cámara y jinete subió a 0.97 y volvió a 0 al despejarse.

Con dos clientes y dos bots se forzó una captura cada 12 s. Solo la víctima vio la derrota durante unos 2.5 s. El primer estado recibido tras recuperar el control mostraba 1.98 s de protección. El captor siguió jugando y sumó 30 puntos en seis capturas.

| Intervalo de 30 s | FPS medios | Tiempo de cuadro p95 |
| --- | ---: | ---: |
| Cliente activo, primera muestra | 59.8 | 20.3 ms |
| Cliente activo, segunda muestra | 60.0 | 20.4 ms |
| Cambio de foco, víctima | 54.4 | 21.2 ms |
| Cambio de foco, captor | 19.1 | 69.9 ms |

El promedio en primer plano se acerca al objetivo de 60 FPS. Hay cuadros que superan 16.7 ms y el rendimiento cae en segundo plano. Falta medir en el cliente publicado.

## RBX-210 · Persecución · 17 dic 2026

Studio local, intervalos de 30 s en primer plano. La partida individual en el jardín con tres bots dio 59.9 FPS medios y 18.5 ms de p95. Con dos clientes y dos bots, el cliente activo durante capturas repetidas dio 59.7 FPS y 20.2 ms de p95. No todos los cuadros entran en 16.7 ms.

En una copia temporal se colocaron ambos participantes dentro de duelo, se inició el pisotón en z=31 y se acercó al captor al huevo tras el vuelo. Los dos clientes recibieron la misma captura en z=53.75, una recompensa y el regreso en z=21. La persecución autónoma y el regreso del bot se verificaron por separado en Luau. La prueba local no mide latencias de internet.

## RBX-250 a 253 · 17 dic 2026

Luau, personaje humano sin obstáculos, pasos de 1/60 s. Los tiempos son de simulación y excluyen transporte, mando y pantalla.

| Medida | Antes | Ahora |
|---|---:|---:|
| Caída desde 8 studs | 1.37 s | 0.67 s |
| Caída desde 16 studs | 2.38 s | 0.98 s |
| Caída desde 24 studs | 3.38 s | 1.30 s |
| Picada desde 16 studs | 0.63 s | 0.43 s |
| Llegar al 90 % de la velocidad aérea | 200 ms | 133 ms |
| Frenar el 90 % en vuelo | 467 ms | 217 ms |
| Invertir dirección hasta el 90 % en vuelo | 250 ms | 167 ms |

Dos pulsaciones separadas por 50 ms producen dos aleteos sucesivos. Se comprobó el tiempo de llegada de la mira, el rebote del Dash sin derribo lateral, la captura en carrera y el alcance normal y dorado de las ondas.

En Studio, copia temporal con dos clientes y dos bots. Se forzaron las posiciones para encadenar embestida, pisotón y una segunda carrera hacia el huevo. Ambos clientes registraron dos usos, una recompensa y el mismo retorno. El motor confirmó reproducción de las voces musicales y carga de bucles ambientales. Hubo errores internos de CoreGui y CreatorType en un cliente local. La simulación siguió funcionando. Tras la prueba se afinó la pista de Meteorito y la cancelación de picada al rebotar. Se repitieron las pruebas Luau y el arranque individual con teclado.

| Ventana de Studio, 30 s | FPS medios | p95 |
|---|---:|---:|
| Víctima activa | 60.0 | 20.2 ms |
| Captor activo | 60.0 | 19.9 ms |
| Víctima en segundo plano o cambio de foco | 22.1 | 69.8 ms |
| Individual en el jardín, compilación final | 60.0 | 18.7 ms |

Hay cuadros por encima de 16.7 ms. Quedan por comprobar el mando físico, la mezcla de oído, la pista original autorizada y la latencia en internet.

## RBX-272 · Rebote y poderes · 17 dic 2026

En Luau se mantuvo la picada 0, 1, 3 y 60 pasos después del pisotón. En las cuatro pruebas la altura ganada fue 4.52 studs. Se verificó otro rebote tras soltar y volver a iniciar la picada. También se comprobó la entrada tardía en Tornado, el impacto único y la conservación del diamante y la carga bajo protección.

Desplazamiento máximo en studs. Rival humano simulado a 3 studs, suelo plano y 27 pasos. En las columnas con oposición el rival corre hacia el atacante al recibir el impacto.

| Poder | Normal con oposición | Dorado con oposición | Normal sin oposición |
|---|---:|---:|---:|
| Viento | 3.74 | 5.19 | 5.65 |
| Tornado | 3.80 | 5.33 | 5.18 |
| Meteorito | 6.31 | 8.16 | 8.81 |
| Dash | 5.19 | 6.49 | 7.45 |

Studio local, muestras de 30 s con foco. Dos clientes y dos bots en una copia temporal registraron el mismo impacto de Dash, derribo, captura y retorno. La ventana activa dio 59.7 FPS de media y 19.8 ms de p95. Un cliente registró errores internos de CoreGui y CreatorType al arrancar. El jardín en la compilación limpia dio 60.0 FPS y 18.7 ms de p95. Hay cuadros por encima de 16.7 ms.

Ambos clientes cargaron el MP3 local de 167.04 s. Se escuchó la salida del sistema en combate y jardín, incluidos los cambios de volumen y silencio con M. Falta validar la vibración en un mando físico. No se publicó la experiencia ni el audio.

## 18 dic · Menú y tres temas locales

RBX-296 a 304. Los MP3 originales se conservaron en Descargas, fuera del repo. Se comprobó por hash la copia local de Studio. Los tres son estéreo de 48 kHz. Energía media de la señal decodificada y ajustes de Soundtrack.luau antes del volumen del usuario.

| Tema | Duración aprox. | RMS en dBFS | Ganancia | Solape al repetir |
|---|---:|---:|---:|---:|
| main | 149.65 s | −18.05 | 0.66 | 2.5 s |
| regular | 164.01 s | −15.17 | 0.47 | 3.4 s |
| fight | 182.69 s | −17.31 | 0.61 | 3.2 s |

El cliente precarga los temas en segundo plano. Mantiene una voz por canción y una adicional para solapar finales. Las transiciones conservan potencia con seno y coseno, sin sincronización de compases ni cambios de velocidad. A menos de 32 studs de un rival válido se activa combate. La tregua dura 4 s y el tema regular continúa desde su pausa. En huevo acelera el pulso de efectos. Ajustar música y efectos no modifica el audio del sistema. Para publicación futura se requieren recursos autorizados y accesibles para la experiencia y atributos main, regular y fight en Soundtrack. No hay pistas públicas configuradas.

En Studio se adelantó cada tema hasta cerca de su final en una copia temporal. Se comprobó el reinicio de cada voz, PlaybackSpeed 1, señal de audio, niveles, silencio y retorno a exploración. Se corrigió la posición heredada al reutilizar una voz. Se escuchó una muestra local de los fundidos preparada con los MP3. La comprobación dentro del motor se hizo con los medidores de reproducción.

Dos clientes locales, ventanas de 8 s tras calentar. Un cliente permaneció en portada mientras el otro combatía. En primer plano se midieron 60.01 FPS con p95 de 19.17 ms en portada, 59.98 y 18.99 en jardín, 59.99 y 19.50 en arena. En segundo plano hubo 15 FPS. El arranque simultáneo y los cambios de foco dieron valores inferiores. Simulador de iPad con entrada táctil, ajustes y continuación. Quedan pendientes el mando físico y la prueba en dispositivos reales.

## RBX-305 a 316 · Combate

Luau, 108 000 pasos con cuatro bots en 30 minutos simulados. Se clasificaron cruces del casco dentro de 2.20 studs tras aplicar las restricciones de altura y plataforma. Antes hubo 153 derribos y 252 rebotes laterales. Tras el ajuste hubo 182 derribos, 43 roces descendentes y 163 rebotes laterales. Se acertaron 160 de 189 cruces en picada (85 %, antes 148 de 200) y 24 de 40 normales (60 %, antes 5 de 13). Cambiaron las trayectorias. La muestra normal es pequeña y no mide precisión humana.

Studio local en primer plano con un cliente y tres bots. Copia temporal con Meteoritos potenciados cada 2.5 s, alternando atacante, cerca de catarinas. La ventana de carga dio 42.25 FPS. En las cinco ventanas siguientes de 8 s hubo 59.98–60.04 FPS, mediana de 16.51–16.70 ms y p95 de 19.97–20.17 ms por cuadro. Medición anterior al ajuste final de pulsaciones y rebote. Falta probar mando y móvil físicos y cuatro clientes simultáneos. El lugar jugable no incluye sondas.

## RBX-317 a 322 · Escala de la isla

Una prueba en Studio con un cliente en primer plano, tres bots y ventanas de ocho segundos recorrió el mapa mediante una copia temporal. Se controló la posición para cambiar de zona, con protección en la arena. El primer intervalo en el nido dio 58.83 FPS y un cuadro de 88 ms. En los cinco siguientes, la ruta del jardín, entrada a la arena, portal de regreso, cascadas y bosque dieron 59.99–60.02 FPS. Medianas de 16.64–16.68 ms y p95 de 18.05–18.93 ms. El cuadro más largo de esos cinco intervalos duró 25.10 ms. Medición anterior al ajuste de la inclinación de roca y el alcance del letrero. Falta medir dispositivos reales y clientes concurrentes.

### Criterios para ampliar el mapa

- Reutilizar la malla de plataforma y el kit de vegetación de Blender. Variar posición, rotación, tamaño y paleta. Compartir contenido de malla, material y textura favorece el [agrupamiento de dibujos en Roblox](https://create.roblox.com/docs/performance-optimization/improve). No importar una copia única de cada árbol. No se midió el número de llamadas de dibujo.
- El cliente organiza elementos estáticos y plataformas en celdas de 32 studs. Activa a 156 y conserva hasta 168 para evitar cambios al bordear una celda. La cámara consulta obstáculos de sectores cercanos. Las partículas de cascada se apagan a 65. Las catarinas, alas y diamantes se muestran hasta 72, 98 y 136 studs respectivamente.
- La simulación conserva colisiones aunque el objeto esté oculto. Indexar cada obstáculo en todas las celdas que toca con margen. El servidor recompone una lista de recursos cercana a los cuatro jinetes cuando alguno cambia de celda. Conserva reapariciones y orden de recogida. No se suspende la IA de un rival por estar fuera de la vista de otro jugador.
- Quitar modelos de la escena conserva memoria. Hoy los modelos se crean al iniciar. Antes de multiplicar otra vez el área, medir el arranque, memoria, llamadas de dibujo y p95 al cruzar sectores en móvil. Si crece la memoria, crear decoración al entrar y reutilizar modelos con un límite. Si crece el tiempo de dibujo, probar versiones simplificadas de árboles y edificios lejanos. Evitar añadir efectos, luces o ciclos por copia.

## Fase D · RBX-323 a 332 y 338 a 341

Studio en primer plano con un cliente y tres bots. Una copia temporal dirigió al jugador a pie desde el estanque a través de la cortina de agua. Para aislar otras zonas se colocó al jugador en puntos de prueba, incluyendo una caída en lava, un chapuzón en el mar y el portal de regreso. Cada ventana duró 8 s.

| Tramo | FPS | p95 por cuadro | Peor cuadro |
|---|---:|---:|---:|
| Arranque de prueba | 41.46 | 19.01 ms | 92.16 ms |
| Entrada a la gruta, primera visita | 59.51 | 18.42 ms | 87.42 ms |
| Cámara de cristal | 60.01 | 18.28 ms | 19.45 ms |
| Caldera y reaparición | 60.00 | 18.52 ms | 20.87 ms |
| Escalas aéreas | 59.99 | 18.31 ms | 21.42 ms |
| Isla Celeste | 60.03 | 17.96 ms | 19.23 ms |
| Mar y regreso | 60.00 | 18.00 ms | 19.38 ms |
| Entrada a la gruta, segunda visita | 60.00 | 18.30 ms | 23.57 ms |

No se aisló la causa del pico inicial. El promedio de arranque incluye la espera previa al primer cuadro de la sonda. Los resultados no garantizan 60 FPS constantes. Quedan las pruebas de cuatro clientes y dispositivos físicos en RBX-336 y 337. Las zonas decorativas se retiran por distancia y los emisores locales se apagan a 72 studs. No hay sondas en el lugar de juego.

Luau verificó las seis escalas y la llegada a Isla Celeste con aleteos y descansos, la prioridad de caída sobre captura, la predicción, derrotas simultáneas, rescate del bot, sustitución del atacante, retirada de catarinas y retorno seguro sin cobro doble.

## Fase E

**RBX-333 y 334.** Cuatro bots durante 108 000 pasos. Se aplicaron ambos pares de radios a los mismos cruces descendentes válidos. Los 153 rebotes laterales quedan fuera del denominador.

| Descenso | Cruces | Distancia media en studs | Antes | Actual |
|---|---:|---:|---:|---:|
| Normal | 23 | 1.34 | 13 | 17 |
| Picada | 172 | 1.33 | 130 | 142 |
| Total | 195 | | 73.3 % | 81.5 % |

Los 36 roces restantes permiten un segundo intento. Es una comparación geométrica con predominio de picadas. Falta medir la precisión humana. `luau tools/check.luau` verifica también el mareo inicial, la reducción con tres pulsaciones y la protección restante para las ocho combinaciones de poder y mejora.

**RBX-335.** Dos recorridos con predicción local, corrigiendo la dirección a 60 y 6 Hz y descansando 80 pasos por plataforma. Ambos alcanzaron 7/7 objetivos aéreos, 5/5 de lava y 5/5 de gruta, con dos puntos de paso en el recodo. Para validar dificultad, observar si un principiante descubre el camino y si un jugador habitual puede acortarlo. Registrar caídas y ayuda necesaria.

**RBX-336.** Studio local, ventanas de 6 s. En la fase D el pico de 114 ms coincidió con la aproximación. Al retrasar 12 s el recorrido apareció un pico de 94 ms en el nido y la entrada dio 60.02 FPS con máximo de 22 ms. Con la carga por proximidad, la entrada temprana dio 59.33 FPS (p95 18.45 ms, máximo 98 ms) y el interior 60.01 FPS (máximo 19 ms). Una copia sin simulación ni escena, con solo un contador de cuadros y sin avatar, registró 84 ms a los 10.85 s. Persiste un tirón de arranque reproducible fuera de la gruta. Comparar en el cliente publicado antes de reducir detalle.

Con servidor y cuatro clientes de Studio en una PC, movimiento y ataques programados en la arena, dos ventanas activas en turnos distintos dieron 60.04 y 60.01 FPS (p95 de 19.09 y 18.76 ms). Al perder foco bajaron a unos 15 FPS. Se recibieron unas 120 actualizaciones por cliente cada 6 s. Muestra simultánea tras el arranque de 1230, 1347, 1151 y 1471 MB según Stats, incluyendo el motor de cada cliente. Hubo pausas de segundos al abrir los cuatro procesos. Esta prueba corta no descarta fugas a largo plazo.

**RBX-337.** El cliente monta sectores cercanos y reutiliza cada visual tras su primera visita. Revisados los perfiles de iPad Pro y Galaxy S22 Ultra en Studio, incluido giro y aleteo táctil en teléfono. Verificar en hardware real el inicio, el primer cruce a la gruta y la arena con cuatro jugadores. Comparar FPS, p95 y memoria tras varias vueltas. Las sondas temporales quedaron fuera de la compilación.

## Combate, elección y travesía · F a K

Copia local instrumentada, ventanas de 6 s con entradas y desplazamientos programados. La primera captura simulada equipó Dash directamente. R seleccionó Dash en la primera pareja. Q equipó Tornado en la segunda y un clic volvió a Dash. El servidor recibió el número de captura que correspondía a cada selección. Luau cubre el vencimiento eliminado, pulsaciones antiguas, recarga, salida del huevo, peligros, retorno, secreto de Meteorito y recompensa única. Los scripts temporales no forman parte del lugar.

| Vista de Studio | FPS | p95 | Máximo | MB de Studio |
|---|---:|---:|---:|---:|
| Nido tras arranque | 59.99 | 18.20 ms | 20 ms | 2698 |
| Playa de Isla Perdida | 60.00 | 18.54 ms | 21 ms | 2706 |
| Gruta del lago | 60.00 | 18.26 ms | 19 ms | 2709 |
| Cristal ancestral | 60.00 | 18.36 ms | 22 ms | 2712 |
| Arena, activo entre cuatro clientes | 59.99 | 18.93 ms | 23 ms | 1431 |

El inicio de un cliente dio 57.48 FPS y otro intervalo tuvo un cuadro de 95 ms. Con cuatro clientes, el activo pasó por 39.41 y 58.33 FPS antes de estabilizarse. Los de fondo rondaron 15 FPS. Medición anterior al último detalle de basalto y roca rompible. Queda probar la ruta completa sin teletransportes, sesiones largas, mando y dispositivos físicos. No inferir estabilidad térmica ni ausencia de fugas de estas muestras.

## Ruinas y coliseo

RBX-163, 382, 383, 385 y 386. Studio en primer plano, un cliente con bots, 40 ventanas de 6 s, traslados automáticos entre diez puntos. Media de 59.94 FPS. Los dos intervalos iniciales tuvieron picos de 99 y 88 ms. Después, 59.99 FPS de media, peor p95 por ventana de 19.80 ms y máximo de 33 ms. Se midió antes del último ajuste de flores, sombra y predicción bajo el agua.

En cuatro visitas a la gruta se registraron 64 094 instancias cada vez. Memoria de instancias entre 108.04 y 108.13 MB, total de Studio de 2756, 2773, 2760 y 2777 MB. Sin crecimiento sostenido en esa muestra. Falta una sesión larga. La lista de olas cercanas se calcula a 2 Hz y se anima a 10 Hz.

Prueba independiente con Sim.preview a 60 Hz y ajustes de dirección a 60 y 6 Hz. Se alcanzaron 36 plataformas en seis rutas con descansos de 80 pasos por aterrizaje. Incluye ascenso, cruce del lago y salida lateral. Falta validar dificultad con mando y táctil.

## Perfiles y regreso · RBX-396 a 406

Studio local en primer plano, un jugador y bots. Ventanas de 6 s de juego con traslados automáticos entre diez puntos. El menú queda fuera del promedio.

| Perfil | Duración | FPS medios | Peor p95 por ventana | Cuadro máximo |
|---|---:|---:|---:|---:|
| Recurrente simulado | 126 s | 59.99 | 19.98 ms | 34 ms |
| Nuevo con reintentos, versión final | 60 s | 59.98 | 19.65 ms | 32 ms |

El primer recorrido precede a los ajustes de activación por primer movimiento y pausa durante pérdida de reserva. En el segundo se provocaron cuatro fallos de carga antes de jugar y un fallo de guardado en la gruta. Se observó la recuperación en el menú y la transición de guardado pendiente a confirmado. Sin errores de script en la repetición final. El recorrido no mide latencia de DataStore, varios clientes simultáneos ni rendimiento móvil.

## Terrenos y adornos · RBX-407 a 409

Studio local, un cliente en primer plano, ventanas de 6 s y traslados programados. Con la estrella equipada, 10 ventanas dieron 59.98 FPS de media, peor p95 de 19.81 ms y máximo de 32 ms. En una segunda corrida con un terreno ocupado por una plaza simulada y un farol, las primeras cinco ventanas dieron 60.01 FPS, peor p95 de 19.19 ms y máximo de 33 ms. Mediciones anteriores al retoque del pedestal del cristal. El selector mueve el modelo ya construido y reemplaza solo el adorno. No se midió en dispositivos físicos ni con dos clientes reales.

Se probaron vista previa, cancelación, confirmación, conservación de favorito al cambiar solo el adorno y retorno por portal al sitio temporal. Luau cubre además la reconexión en otra plaza, el desbloqueo y los conflictos en 64 distribuciones con cuatro perfiles. Queda comprobar persistencia entre servidores en RBX-195.

## RBX-436 · Picada táctil local

- Studio, simulador iPad Pro M5 de 13 pulgadas en esta PC. En copia temporal con jinete suspendido a 10 unidades y bot fijo debajo, dos toques con el puntero generaron dos órdenes y dos impactos confirmados. Se corrigió la réplica privada de started que impedía reconocer rivales al comenzar. Se ampliaron las marcas tras la medición.
- Ocho ventanas de 6 s dieron 59.8 FPS de media. Pico inicial de 89 ms. Tras los primeros 12 s, 60.0 FPS de media, p95 por ventana de 19.22 a 19.43 ms y pico de 22 ms. La emulación reproduce la interfaz sobre el hardware de la PC.
- Prueba previa con catarinas móviles, alternando entradas sintéticas. 11 contactos en 14 intentos táctiles y 12 en 14 con botón. Las tres selecciones táctiles rechazadas coincidieron con la misma plataforma. Sin posiciones emparejadas, la muestra no permite concluir qué método es más preciso.
- Pendiente en teléfono y tableta físicos. Alternar botón y toque en los mismos puntos con rivales móviles, probar palanca simultánea, giros y toques accidentales, registrar facilidad, aciertos y tiempos de cuadro.

## RBX-421 a 426 · Lectura en partida

Studio en esta PC, simulador iPad Pro M5 de 13 pulgadas. Una copia desechable alternó estados de cliente en Duelo con combo, huevo protegido y capturable, selector Meteorito/Dash y lava. La alerta no desplazó los botones (Y 60 antes, durante y después). Se omitieron las pistas al perseguir el huevo y elegir un poder.

Primeras seis ventanas de 6 s tras el ajuste, 59.8 FPS de media y un cuadro de 85 ms al arrancar. En los últimos 24 s de esa muestra, 60.0 FPS de media, p95 por ventana entre 19.27 y 19.65 ms, máximo de 24 ms. Es una prueba de presentación con estados simulados. Queda validar la lectura y el rendimiento en móviles físicos.

## RBX-430 · Menús

Studio en esta PC, una persona y bots. En copias temporales se recorrieron inicio, vista previa, descarte, aplicación de adorno con confirmación del servidor local, ajustes, ayuda y retorno a la partida. Cinco ciclos dejaron 33 descendientes en el panel, igual que al inicio. El control local de geometría cubre cuatro páginas en ocho tamaños. La simulación no sustituye probar un teléfono, tableta y mando físicos.

- iPad Pro M5, área útil 1374 × 972, antes del ajuste de contraste y pantallas compactas. Primeros 6 s a 54.92 FPS con pico de 367 ms en el arranque. Siguientes 6 s a 60 FPS. Se observó un cuadro de 139 ms en la ventana que incluyó el cambio de emulación.
- Galaxy S22 Ultra, área útil 677 × 280, versión ajustada. Seis ventanas de 6 s a 59.51 FPS de media, pico de 89 ms. Últimos 24 s a 59.99 FPS, mediana por ventana de 16.67 a 16.76 ms, p95 de 18.06 a 18.19 ms y pico de 22 ms. Sin desbordamiento registrado. Incluye cambios de menú y retorno al jardín, sin recorrido de combate.

## Estabilización local · RBX-437 a 441

Se usó una copia temporal con el servidor local de Studio, cuatro clientes en la misma PC conectada a corriente y el emulador de Galaxy S22 Ultra. La primera sonda se insertó también en Prediction por error. Esa corrida se descartó y la copia se regeneró con comprobación de inserción única. En la corrida final se alternó el foco entre los cuatro clientes. Las mediciones de fondo reflejan el límite de Studio en esta máquina.

Carga reproducible. Cada 900 pasos se colocaron dos parejas en posición de derribo y se alineó al atacante con el huevo después de su protección. Entre contactos programados, la IA dirigió el movimiento. Sim.step resolvió impactos y premios. Cada cliente envió sus elecciones automáticas por Flight con el número de captura. Una vez por segundo de simulación, cuando el envío coincidió con el paso, se contrastaron plaza, ocupante, derribos, golpes recibidos, capturas, puntos, poder, oferta, huevo y derrota. El contraste solo cubre los campos y pasos muestreados.

Prueba complementaria en Luau, separada del render. Ocho perfiles de memoria, cuatro plazas, 1800 sustituciones y 216 000 pasos (una hora de simulación acelerada). Se verificaron totales al volver, adorno, reinicio de marcadores y separación entre estado privado y público. Cada 300 rotaciones, tras liberar referencias de la prueba y recoger basura, permanecieron cuatro jinetes humanos referenciados y 373 KB de heap de Luau. No mide la memoria del motor. La regresión de descanso heredado falló antes de corregir la IA y pasó después.

Antes de las salidas, se activaron los cuatro clientes por turnos. En ventanas completas de 10 s sin cambio de foco ni carga inicial se observaron 59.91 a 60.02 FPS en los cuatro turnos. Los intervalos que incluyeron un cambio de foco mezclaron cadencias de unos 15 y 60 FPS. El primer arranque simultáneo incluyó pausas de segundos.

El servidor retiró al cuarto ocupante y colocó un bot en los pasos 9738 y 20334. Los pasos 11436 y 21724 registraron los nuevos clientes en la misma plaza. Studio generó identidades distintas. La transición mantuvo a los otros tres clientes conectados. Durante el alta de los procesos se midieron cuadros del servidor de 262 y 227 ms respectivamente y unas 19 entregas/s en esas ventanas. No se atribuyen esos picos a una conexión desde otro dispositivo.

Se analizaron los pasos 1269 a 39600 antes de una interrupción del entorno que desconectó a los clientes. Hubo 571 muestras completas con cuatro clientes y 46 con tres y un bot. Ninguna discrepancia en los campos comparados. Tras el segundo recambio, en 28 ventanas de 10 s del cliente activo desde el paso 23400, se midieron 59.99 FPS de media, p95 por ventana de 19.51 a 20.39 ms, pico de 105 ms y 20.03 entregas/s. Las ventanas de fondo rondaron 15 FPS.

RBX-440 sigue abierto. Stats.InstanceCount del servidor con cuatro clientes pasó de 60 912 a 61 183 y 61 454. Cada salida restó 250 instancias y cada entrada añadió 521. El conteo se estabilizó entre recambios. No se ejecutó la comparación con un lugar vacío. No está confirmado si la diferencia proviene de Studio o del juego.

## RBX-442 · Fiesta local

Prueba individual en Studio con emulación Galaxy S22 Ultra Q15. Una copia de prueba forzó tres aterrizajes y situó la cámara frente al escenario. En ventanas de 4 s, la primera con arranque y aparición promedió 56.73 FPS. Las cuatro siguientes dieron 59.99, 59.26, 59.97 y 60.04 FPS con p95 de 18.77 a 19.14 ms. El servidor registró discovered 16 y decor 4. Studio cargó el clip de 2.25 s. Tras medir se separó la preparación de los personajes entre el primer y segundo acierto y se bajó el título. No se repitió la medición con esos ajustes. No representa rendimiento en teléfono físico ni con cuatro clientes.

Pageant reutiliza los modelos, 16 patatas y coronas por plaza. Se actualiza con Flight a 20 Hz y retira el conjunto fuera de 137 studs, con reentrada a 125. En reposo solo se ven los brotes. El servidor evalúa aterrizajes en los pasos de simulación y solo replica cambios del atributo Harvest.

## RBX-443 a 446 · Comparativa de pasto en el Jardín de vuelo

Studio individual, emulación Galaxy S22 Ultra Q15, viewport lógico 677 × 338, FOV 58, jinete quieto y HUD oculto. Piloto retirado en RBX-452. Se conservan las capturas locales. Cada cambio descarta 2 s y registra unos 7 s con RenderStepped. FPS sobre reloj de pared. Mediana y p95 de los intervalos en ms. Solo se incluyen ventanas completas.

| Vista | Variante | Cuadros | FPS | Mediana | p95 | Máximo |
|---|---|---:|---:|---:|---:|---:|
| Baja | Original inicial | 417 | 59.43 | 16.65 | 19.26 | 96.51 |
| Baja | Terrain | 421 | 60.01 | 16.66 | 19.28 | 21.42 |
| Baja | Blender | 421 | 60.03 | 16.88 | 19.14 | 20.20 |
| Baja | Original repetido | 421 | 60.01 | 16.77 | 18.97 | 21.80 |
| Aérea | Original | 422 | 60.01 | 16.65 | 19.33 | 21.53 |
| Aérea | Terrain | 421 | 60.01 | 16.74 | 19.21 | 21.04 |
| Aérea | Blender | 421 | 60.01 | 16.73 | 19.17 | 20.87 |

No hay ventaja medible en FPS al límite de 60. El pico inicial no se repitió. No se cuantificaron consumo de GPU, transiciones, recorridos largos ni un teléfono físico. Las plantas originales ocultas siguen en memoria. El viento nativo está activo y las tarjetas son estáticas.

Terrain llena bien las praderas y disimula la repetición. El piloto tapa señales del portal y parte de las vallas. Se recomienda recortar esas franjas y reservar Blender para bordes bajos, sin extender aún al mapa. Las tarjetas presentan huecos y cruces visibles en picada. Capturas locales y comparador en outputs/referencias/Valle.html.

## RBX-447 a 466 · Mapa completo

Prueba local de presentación con Studio individual, emulación S22 Ultra Q15, HUD oculto y FOV 58. Dos compilaciones consecutivas con cámaras fijas y el mismo encuadre por zona. En la copia de diagnóstico el jinete permanece en el jardín y la cámara activa el decorado de cada destino. Tras 1.5 s se tomaron 4.5 s de intervalos RenderStepped por vista. Cada fila final contiene 270 o 271 cuadros. FPS por duración acumulada. Menor p95 es mejor.

| Vista | FPS anterior | FPS final | p95 final ms | Máximo ms | Studio final MB |
|---|---:|---:|---:|---:|---:|
| Jardín al inicio | 59.12 | 59.79 | 19.22 | 45.48 | 2925 |
| Cascada | — | 60.01 | 19.03 | 20.12 | 2801 |
| Caldera | 60.02 | 60.03 | 19.40 | 20.66 | 2808 |
| Lago | 60.01 | 60.00 | 19.18 | 21.07 | 2815 |
| Costa | 60.01 | 59.97 | 19.31 | 20.55 | 2824 |
| Jardín aéreo | — | 59.99 | 19.34 | 20.57 | 2818 |

GetTotalMemoryUsageMb mide el proceso completo. Tras el inicio, las vistas comparables anteriores marcaron 2750 a 2759 MB y las nuevas 2808 a 2824 MB. Son sesiones breves de distinto orden. No permiten atribuir toda la diferencia a Terrain ni medir fugas. No garantizan 60 FPS en vuelo, multijugador ni dispositivos físicos. No se probó manualmente el modo de calidad baja.

3344 de 12644 celdas interiores en Corona y 447 de 2254 en Perdida recibieron Grass. Se excluye el borde de cada isla del denominador. Los rayos contra Terrain confirmaron Water en el mar a −8 y las cinco pozas a 0. Luau confirmó recuperación, huevo, bots, segundo impacto de lava y rutas. El arroyo de cascadas conserva su paso seguro. Las capturas y el comparador quedan fuera del repositorio en outputs/referencias/Islas.html.
