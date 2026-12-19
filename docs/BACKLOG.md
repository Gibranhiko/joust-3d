# Roblox · Prueba de jugabilidad

Los [tickets web](../games/web/docs/BACKLOG.md) quedan pausados.

- DONE RBX-100 · Etiqueta local web-mvp-v1 en 605fa90. Web verificada en su nueva carpeta.
- DONE RBX-101 · Separar games/web, games/roblox y assets/blender.
- DONE RBX-102 · Documentar arquitectura y decisiones.
- DONE RBX-103 · Guías de ingeniería en Roblox y reglas Luau.
- DONE RBX-104 · Instalar Studio, Rojo y Luau. Generar el archivo local de Studio.
- DONE RBX-105 · Preservar fuentes Blender y generar las piezas nativas de los jinetes.
- DONE RBX-106 · Alba, tres plataformas e isla verificadas en Studio. HUD despejado y cuatro salidas con espacio para volar.
- EN PRUEBA RBX-107 · Mando físico. Comprobar carrera, ritmo de aleteo, aterrizaje y cancelación del centrado con R3 en la misma sesión de RBX-382.
- DONE RBX-108 · Dos clientes confirmaron el mismo derribo, huevo, captura, Meteorito y 15 puntos. La sustitución al salir se comprobó en la sesión previa.

## Rendimiento y respuesta en Roblox

Resultados y método en [MVP](roblox/MVP.md#respuesta-de-los-controles). Ahora toca contrastar las mediciones de Studio con juego en primer plano.

- EN PRUEBA RBX-109 · PC. Falta contrastar Present y FPS en pantalla con la misma compilación, foco y alimentación en ambas GPU. Si reaparece el bajón de la antigua prueba de RBX-120, aislarlo con RBX-112.
- DONE RBX-110 · P1 · Predicción local con confirmación a 20 Hz. Sin aumentos de frecuencia. Verificados el aleteo con retraso, la transición de huevo y el marcador de ambos clientes.
- CONSOLIDADO RBX-111 · Vuelo a 200 ms e inversión a 67 ms. Aterrizaje y R3 pendientes en RBX-107.
- CONDICIONAL RBX-112 · P1 · Si hay fotogramas lentos, localizar el coste dominante en cliente o servidor. Comparar animación de jinetes, escena, sombras y simulación. Optimizar solo lo medido y repetir RBX-109. Registrar diferencia del p95 y verificar que se distinguen poderes, huevos y aterrizajes.
- CONSOLIDADO RBX-113 · Sustituido por RBX-437 a 439 para Studio y RBX-295 para el mínimo de 30 FPS en el dispositivo más limitado.

La asistencia de picada, las recompensas y los perfiles figuran en los incrementos siguientes.

## Identidad visual de Isla Corona

[Dirección artística y validación](roblox/MVP.md#arte). Conservar 60 FPS en la máquina de referencia. Sin cambios de simulación, HUD ni red. [Mediciones locales](roblox/RENDIMIENTO.md#isla-corona--rbx-114-a-rbx-117).

- DONE RBX-114 · P0 · Sol cálido, sombras frías, profundidad de cielo y brillo selectivo.
- DONE RBX-115 · P0 · Pradera con caminos, plataformas de roca, arboleda y cascadas animadas. Mantener libre el área de caída.
- DONE RBX-116 · P0 · Aleteo, carrera, vuelo, picada, derribo, huevo, captura y pérdida de poder con efectos locales.
- DONE RBX-117 · P0 · Diferenciar Tornado, Meteorito y Dash por silueta y movimiento. Limpiar rastros al cambiar de estado.
- DONE RBX-118 · P1 · Brisa, Brasa y Chispa desde Blender, Alba con paleta propia. Nueve mallas compartidas verificadas en Studio. Revisar permisos antes de publicar.

## Poderes y exploración

[Reglas y alcance](roblox/MVP.md#exploración). Mantener una partida sin reloj y cuatro jinetes. El guardado se incorpora en fase D. Tienda y publicación fuera del MVP local.

### A · Energía y carga

- DONE RBX-121 · P0 · Viento inicial, reserva de poder separada, 100 máximo, 15 por uso y regeneración de emergencia hasta 15. Sin esperas salvo la propia animación.
- DONE RBX-122 · P0 · Pulsar y soltar F/X. Un segundo de carga cuesta 35 y mejora cada habilidad. Validar coste, duración y alcance en servidor.
- DONE RBX-123 · P0 · Alitas +20, captura +30, diamantes restauran ambas barras. Reaparición y recogida única compartida.
- DONE RBX-119 · P0 · HUD superior con iconos, dos barras y progreso de carga. Mantener despejada la zona de caída.

### B · Territorio

- DONE RBX-124 · P0 · Radio 110, doce plataformas, rutas terrestres y aéreas. Mantener los cuatro despegues libres.
- DONE RBX-125 · P1 · Plaza, bosque, cascadas, zona volcánica y playa diferenciados con color y referencias visibles desde el aire.

### C · Vida y respuesta

- DONE RBX-126 · P1 · Doce catarinas en grupos. Caminan, solo se derrotan al caer encima, dan rebote y alita o diamante ocasional. Sin daño por roce ni bajas de área.
- DONE RBX-127 · P1 · Bots alternan exploración, recarga, combate y persecución de huevos.
- DONE RBX-128 · P1 · Señales visuales y sonoras de carga, disparo y recompensa sin subir assets.

### D · Validación

- CONSOLIDADO RBX-120 · La antigua caída de 59.9 a 31.5 FPS no tiene causa demostrada. Comparación con foco y alimentación en RBX-109, multijugador en RBX-437 y dispositivo modesto en RBX-295.

## Combate y fijación manual

[Diseño](roblox/MVP.md#picada-asistida). [Resultados locales](roblox/RENDIMIENTO.md#bots-y-fijación-manual). La picada asistida sustituye la fijación manual en RBX-166.

- DONE RBX-132 · Preparar, alinear, atacar y retirarse tras rebote o fallo. Reducir al menos 70 % los rebotes repetidos.
- DONE RBX-133 · Anticipar movimiento sin corregir continuamente la trayectoria de una picada comprometida.
- DONE RBX-134 · Elegir habilidades por situación, cargar en oportunidades claras y perseguir huevos.
- DONE RBX-135 · Diferenciar tendencias, repartir objetivos y evitar concentrarse en el jugador.
- DONE RBX-129 · LB o Tab fija y libera jinetes y catarinas. Cambio direccional de objetivo.
- DONE RBX-130 · Encuadre suave y mira blanca, amarilla o verde. Respetar cámara manual.
- DONE RBX-131 · Ayuda horizontal de hasta 30 % durante descenso, sin picada automática.
- DONE RBX-136 · Repetir tres escenarios de dos minutos y medir fotogramas en Studio con la asistencia activa.

## Modo huevo · presentación

[Diseño y tiempos](roblox/MVP.md#cascarón-y-renacimiento)

- DONE RBX-137 · Cascarón crema ovoide sin banda ni ojos y con parpadeo de protección.
- DONE RBX-138 · Gota visible desde la cámara, reacción al peligro, balanceo, salto y aterrizaje.
- DONE RBX-139 · Grieta progresiva desde el segundo 4, temblor y brillo al cerrar la captura.
- DONE RBX-140 · Distinguir escape y captura con sonido, fragmentos, humo y rebote del jinete.
- DONE RBX-141 · Reutilizar efectos locales y medir la secuencia en Studio con objetivo de 60 FPS.

## Primer vuelo

[Recorrido](roblox/MVP.md#primer-vuelo) · [Pruebas](roblox/RENDIMIENTO.md#primer-vuelo)

- DONE RBX-142 · Ampliar Isla Corona y conectar valle, jardín, parkour, duelo y arena.
- DONE RBX-143 · Aparición segura y contactos limitados por territorio.
- DONE RBX-144 · Una pista contextual por acción y dispositivo durante la sesión.
- DONE RBX-145 · Ascenso opcional de plataformas y alitas.
- DONE RBX-146 · Jardín de práctica con catarinas.
- DONE RBX-147 · Rival de entrenamiento y combate territorial.
- DONE RBX-148 · Portal de acceso directo a la arena.
- DONE RBX-149 · Desvíos de exploración y diamante tras las cascadas.
- DONE RBX-150 · Probar recorrido, territorios y rendimiento local a 60 FPS.
- DONE RBX-151 · Rediseñar catarinas y animar seis patas en dos trípodes.

## Rendimiento por distancia y muestra del valle

[Diseño](roblox/MVP.md#muestra-del-valle) · [Mediciones](roblox/RENDIMIENTO.md#detalle-por-distancia-y-valle)

- DONE RBX-152 · Medir fotogramas, CPU, GPU, actualización de jinetes y simulación.
- DONE RBX-153 · Reducir animación a distancia y conservar al jugador y al objetivo.
- DONE RBX-154 · Limitar efectos y limpiar estelas al cambiar de distancia.
- DONE RBX-155 · Agrupar vegetación y detalles por sectores.
- DONE RBX-156 · Evaluar coste de IA en zonas vacías y efecto sobre el combate.
- DONE RBX-157 · Validar transiciones y comparar el mismo recorrido en Studio.
- DONE RBX-158 · Definir paleta, formas y muestra del valle.
- DONE RBX-159 · Kit reutilizable de Blender para la muestra.
- DONE RBX-160 · Extender el diseño de la plataforma piloto a las demás islas.
- DONE RBX-161 · Extender terreno y caminos fuera del tramo inicial.
- DONE RBX-162 · Completar valle y jardín tras revisar la muestra.
- DONE RBX-163 · Ruinas escalables, campo de duelo y coliseo con emblemas y columnas reutilizadas.
- DONE RBX-164 · Agua, cascadas y atmósfera.
- DONE RBX-165 · Auditoría visual y de rendimiento del mapa completo.

## Controles directos

[Diseño](roblox/MVP.md#picada-asistida)
- DONE RBX-166 · Detectar automáticamente candidatos en el aire y liberar LB, Tab y palanca derecha.
- DONE RBX-167 · Picada con ayuda limitada, dirección contraria y esquiva.
- DONE RBX-168 · Retícula predictiva y cámara suave.
- DONE RBX-169 · Disparo al presionar X o F.
- DONE RBX-170 · Eliminar carga manual y normalizar usos.
- DONE RBX-171 · Diamante potencia el siguiente uso válido.
- DONE RBX-172 · Cinco segmentos y efecto dorado.
- DONE RBX-173 · Actualizar pistas y decisiones de bots.
- DONE RBX-174 · Probar jugabilidad, predicción y rendimiento en Studio.

## Visibilidad, recompensas y rutas

- DONE RBX-175 · Visibilidad del cuerpo y objetivo tras plataformas.
- DONE RBX-176 · Atenuación gradual y recuperación de obstáculos.
- DONE RBX-177 · Contactos de borde, techo y estructuras.
- DONE RBX-178 · Contacto lateral con catarinas y huevos.
- DONE RBX-179 · Reacción y protección temporal.
- DONE RBX-192 · Alas azules animadas, diamantes dorados y avisos de recompensa según capacidad.
- DONE RBX-182 · Retirar ramas redundantes de bots y costos duplicados.
- DONE RBX-183 · Validación de contactos y rendimiento.
- DONE RBX-186 · Identidad y señales por zona.
- DONE RBX-187 · Remolino, luz y sonido de portales.
- DONE RBX-188 · Regreso y acceso aéreo.
- DONE RBX-189 · Transición y llegada protegida.
- DONE RBX-190 · Rutas de parkour y coleccionables.
- DONE RBX-191 · Medir recorridos, densidad y rendimiento.

## Fase D · Hogar y progreso

[Diseño y validación](roblox/MVP.md#hogar-y-progreso)

- DONE RBX-185 · Guardar puntos históricos y nivel construido. Clasificación por sesión.
- DONE RBX-184 · Espacio personal con nombre y color, inicio de sesión y descanso. Conservar reaparición en combate.
- DONE RBX-193 · Tres apariencias, mejora al mantener X o F y celebración. Sin gasto de puntos.
- DONE RBX-194 · Probar recuperación, construcción, aislamiento por plaza, reconexión y rendimiento con el mapa renovado.
- CANCELLED RBX-180 y RBX-181 · Se descartan la moneda de plumas y su contador. Se reutilizan los puntos.

- TODO RBX-195 · Con autorización para publicar en una experiencia de prueba, verificar DataStore entre servidores y medir en dispositivos separados.

El arte de esta fase se sigue en RBX-160 a RBX-165. Se posponen la construcción libre, el coliseo monumental y las ruinas detalladas.

## Captura y visibilidad

[Diseño](roblox/MVP.md#captura-y-visibilidad)

- DONE RBX-196 · Comprobar obstáculos entre cámara y jinete sin usar la mira.
- DONE RBX-197 · Evitar parpadeos y recuperar opacidad tras el cruce.
- DONE RBX-198 · Resolver la derrota una sola vez y bloquear interacciones durante 150 pasos.
- DONE RBX-199 · Comprimir y absorber el huevo al capturarlo.
- DONE RBX-200 · Comunicar la derrota local con cámara, mensaje y sonido.
- DONE RBX-201 · Animar la vuelta en la zona y dar dos segundos de protección al retomar el control.
- DONE RBX-202 · Diferenciar impacto, captura, escape y reaparición.
- DONE RBX-203 · Pruebas de contactos, cámara, replicación y rendimiento en Studio.

## Persecuciones fuera de la arena

- DONE RBX-204 · Sustituir el límite físico por un territorio flexible para los bots.
- DONE RBX-205 · Dejar salir a los huevos de jugadores y bots sin habilitar portales.
- DONE RBX-206 · Continuar combates y capturas entre participantes fuera de la línea.
- DONE RBX-207 · Regresar al territorio y mantener seguro el jardín.
- DONE RBX-208 · Detectar falta de avance y probar un desvío lateral.
- DONE RBX-209 · Variar patrullas, recoger recursos cercanos y anticipar brincos.
- DONE RBX-210 · Validar límites, persecución, replicación y FPS en Studio.

## Pulido de jugabilidad y sonido

### A · Movimiento y controles

- DONE RBX-211 · Parámetros compartidos y medición base.
- DONE RBX-212 · Carrera y aceleración en tierra.
- DONE RBX-213 · Giros y frenado en vuelo.
- DONE RBX-214 · Gravedad y velocidad terminal.
- DONE RBX-215 · Ventana de aleteo y pulsaciones rápidas.
- DONE RBX-216 · Inicio y cancelación de picada.
- DONE RBX-217 · Entradas de teclado, palancas y gatillos.
- DONE RBX-218 · Mira, cámara y predicción.

### B · Colisiones

- DONE RBX-219 · Bordes, techos y plataformas.
- DONE RBX-220 · Rebote según velocidad y ángulo.
- DONE RBX-221 · Separación sin perder dirección.
- DONE RBX-222 · Pisotón y choques rápidos.
- DONE RBX-223 · Aterrizaje proporcional.
- DONE RBX-224 · Velocidad de cámara y vibración. Falta validar la sensación con mando físico.

### C · Poderes

- DONE RBX-225 · Reglas de impacto y protección.
- DONE RBX-226 · Dash ofensivo y captura en carrera.
- DONE RBX-227 · Tornado desestabiliza.
- DONE RBX-228 · Meteorito con onda.
- DONE RBX-229 · Viento defensivo.
- DONE RBX-230 · Balance dorado y consumo.
- DONE RBX-231 · IA y contrajuego.

### D · Recompensas

- DONE RBX-232 · Jerarquía de efectos.
- DONE RBX-233 · Impacto de derribo.
- DONE RBX-234 · Guía de persecución y captura.
- DONE RBX-235 · Celebración de poder robado.
- DONE RBX-236 · Transferencia al HUD.
- DONE RBX-237 · Recompensas distinguibles.
- DONE RBX-238 · Prioridad de mensajes.

### E · Sonido

- DONE RBX-239 · Preparar Floating Feathers. Pendiente autorización para subir el MP3 original.
- DONE RBX-240 · Mezcla musical dinámica.
- DONE RBX-241 · Vuelo, pisadas, caída y aterrizaje.
- DONE RBX-242 · Identidad sonora de poderes.
- DONE RBX-243 · Choques y cascarón.
- DONE RBX-244 · Recompensas y progresión.
- DONE RBX-245 · Ambiente y volumen.

### F · Objetivos

- DONE RBX-246 · Primer recorrido.
- DONE RBX-247 · Pistas del poder equipado.
- DONE RBX-248 · Puntos, puesto y siguiente nido.
- DONE RBX-249 · Retirar pistas aprendidas.

### G · Validación

- DONE RBX-250 · Tiempos de respuesta.
- DONE RBX-251 · Rendimiento y estabilidad.
- DONE RBX-252 · Replicación y combates.
- DONE RBX-253 · Balance y documentación.

### H · Música local y catarinas

- DONE RBX-254 · Diagnóstico de volumen y reproducción.
- DONE RBX-255 · Integración local del MP3 original en Studio.
- DONE RBX-256 · Mezcla y prueba de escucha con M.
- DONE RBX-257 · Proteger el rebote de la picada anterior.
- DONE RBX-258 · Impulso, compresión, sonido y partículas.
- DONE RBX-259 · Pruebas de rebotes consecutivos.

### I · Poderes

- DONE RBX-260 · Separar frenado e impulso.
- DONE RBX-261 · Viento defensivo.
- DONE RBX-262 · Columna sostenida de Tornado.
- DONE RBX-263 · Meteorito rápido y onda de 9 studs.
- DONE RBX-264 · Embestida y rebote de Dash.
- DONE RBX-265 · Conservar recursos bajo protección de combate.
- DONE RBX-266 · Balance normal y dorado con oposición.

### J · Impactos

- DONE RBX-267 · Destello en impactos confirmados.
- DONE RBX-268 · Acentos diferentes al lanzar y conectar.
- DONE RBX-269 · Reacción del rival.
- DONE RBX-270 · Cámara y vibración compatible.
- DONE RBX-271 · Ajustar uso de poderes de los bots.
- DONE RBX-272 · Validar replicación y rendimiento local.

## Rendimiento local y red

- DONE RBX-273–275 · Comparar batería y corriente, ritmo de cuadros y entregas de Flight sin cambiar física ni calidad.
- DONE RBX-276–279 · Recorrer objetos visibles, filtrar objetivos de bots antes de calcular distancias y actualizar el letrero solo si cambia el progreso. Conservar las animaciones y el alcance.
- DONE RBX-280–282 · Omitir valores iniciales en Flight y comparar ambos formatos con cuatro clientes. Mantener los controles y la frecuencia de envío.
- DONE RBX-283–286 · Medir memoria durante combate prolongado, salida de cliente y recuperación de plaza. [Resultados y límites](roblox/RENDIMIENTO.md).

## Jugar juntas · celular y tablet

Meta de la primera prueba familiar. De dos a cuatro amigas entran en la misma isla desde sus dispositivos, se reconocen y persiguen un huevo sin ayuda. Conservar una partida por servidor, sin cuentas propias, chat adicional, salas ni tiendas.

### A · Viabilidad del grupo

- ACTIVE RBX-287 · Reglas documentadas en MVP.md. Falta verificar con el titular la [prueba anticipada de Roblox](https://create.roblox.com/docs/production/publishing/publish-games-and-places#invite-early-testers). Verificar edad, amistad de confianza cuando corresponda, controles familiares y permiso para unirse. Confirmar acceso sin gasto antes de convocar. Sin pedirles datos personales, ampliar privacidad ni dar permisos de edición. Solicitar autorización antes de subir el lugar o invitar.

### B · Dos pulgares

- EN PRUEBA RBX-288 · HUD verificado en Studio con teléfono y tableta (RBX-430). Confirmar que ambos pulgares dejan visible el aterrizaje en dispositivos reales.
- EN PRUEBA RBX-289 · Palanca, carrera y arrastre implementados. En RBX-295 comprobar dos dedos simultáneos, soltar y girar sin disparar picada.
- EN PRUEBA RBX-290 · Aleteo, picada, huevo y construcción implementados. Falta probar cancelación multitáctil y retorno desde otra aplicación en móvil real.
- EN PRUEBA RBX-291 · Pistas y ayuda por dispositivo verificadas en Studio. Falta alternar táctil y mando físico sin activar acciones al cambiar.

### C · Reconocerse

- EN PRUEBA RBX-292 · Identidades y plazas coherentes en la simulación local. Validar con amigas el reconocimiento propio, de rivales, bots, huevo y nido sin depender del color.
- EN PRUEBA RBX-293 · Etiquetas por identidad y distancia implementadas. Confirmar oclusión y dos nombres visibles iguales durante el piloto. La prueba local de recambio de plaza se registra en RBX-439.

### D · Prueba cerrada con permiso

- TODO RBX-294 · Tras autorización, habilitar móvil y cuatro plazas en una versión de prueba con acceso restringido al grupo. Verificar que una amiga entra y el resto usa [Unirse](https://en.help.roblox.com/hc/en-us/articles/203314220-How-to-follow-or-join-another-player-in-experiences) si está disponible. Confirmar el mismo servidor en dos cuentas antes de invitar al resto. Si Roblox no ofrece esa opción en la vista previa, comprobar ingreso por invitación y detener el piloto si las separa.
- TODO RBX-295 · Probar con dos y cuatro participantes, incluyendo celular y tablet reales. Reconocerse, correr, volar, pisar, escapar, usar poder y volver al nido. Verificar salida, reemplazo por bot y reingreso sin duplicados. Medir FPS, p95 y memoria durante 10 min de juego. Objetivo 60 FPS y mínimo jugable 30 en el dispositivo más limitado. Registrar modelos y resultados sin identificadores de cuenta.

## Entrada y música local

- DONE RBX-296 · Portada con Jugar, Cómo jugar y Ajustes. Navegación táctil, teclado, ratón y mando.
- DONE RBX-297 · Vista del nido y transición al vuelo. Entrada segura sin detener a otros jugadores.
- DONE RBX-298 · Música, efectos, vibración y cámara por sesión. Ajustes durante la partida.
- DONE RBX-299 · Guía de acciones según el dispositivo.
- DONE RBX-300 · Identidad de Roblox en portada, nombres, captura y nidos. Reservar alias para bots.
- DONE RBX-301 · Medir y preparar tres MP3 locales sin modificar originales.
- DONE RBX-302 · Precarga, niveles, repetición y fundidos de potencia constante.
- DONE RBX-303 · Detectar amenaza, mantener tensión en huevo, atenuar en derrota y recuperar exploración.
- DONE RBX-304 · Validar sonido, controles, concurrencia y ritmo de cuadros en Studio.

## A · Contactos

- DONE RBX-305 · Medir cruces, roces y rebotes.
- DONE RBX-306 · Ampliar radios de pisotón.
- DONE RBX-307 · Aturdir con roces descendentes.
- DONE RBX-308 · Conservar rebote con picada sostenida.
- DONE RBX-309 · Conservar inercia lateral.
- DONE RBX-310 · Compartir radios con la mira.

## B · Aturdimiento

- DONE RBX-311 · Estado y autoridad del servidor.
- DONE RBX-312 · Cuatro poderes contra jinetes.
- DONE RBX-313 · Catarinas vulnerables y quietas.
- DONE RBX-314 · Evitar cadenas y permitir remates.
- DONE RBX-315 · Estrellas, tambaleo, audio y vibración.
- DONE RBX-316 · Recuperación por pulsaciones y bots.

## C · Isla principal

- DONE RBX-317 · Separar límites y geometría.
- DONE RBX-318 · Probar radio de 260 studs.
- DONE RBX-319 · Separar rutas, arenas y portales.
- DONE RBX-320 · Elegir cuatro nidos de ocho puntos seguros por servidor.
- DONE RBX-321 · Redistribuir recursos, plataformas y catarinas.
- DONE RBX-322 · Activar por proximidad.

## D · Exploración

- DONE RBX-323 · Abismos y agua profunda.
- DONE RBX-324 · Regreso a puntos seguros.
- DONE RBX-325 · Corrientes descendentes visibles.
- DONE RBX-326 · Ruta de lava.
- DONE RBX-327 · Isla Celeste y escalas aéreas.
- DONE RBX-328 · Diamante y portal de regreso.
- DONE RBX-329 · Caverna tras la cascada.
- DONE RBX-330 · Parkour interior y cámara secreta.
- DONE RBX-331 · Luciérnagas y audio interior.
- DONE RBX-332 · Cámara, transparencia y colisiones interiores.

## E · Validación

[Mediciones y límites de la prueba local](roblox/RENDIMIENTO.md#fase-e).

- DONE RBX-333 · Comparar radios con las mismas trayectorias de bots.
- DONE RBX-334 · Validar cuatro poderes, versiones doradas y recuperación por pulsaciones.
- EN PRUEBA RBX-335 · Las tres rutas pasan con dos cadencias simuladas. Pendiente observar a principiantes y expertos sin guía.
- DONE RBX-336 · Medir FPS y memoria con cuatro clientes locales y aislar el pico de la gruta.
- CONSOLIDADO RBX-337 · Carga por proximidad y controles comprobados en emulador. Inicio, primer cruce a la gruta y arena con cuatro jugadores pasan a RBX-388.

## Agua · Integrada en la fase D

- DONE RBX-338 · Retirar el tope circular para vuelo libre. Validar agua profunda y límite exterior de emergencia en servidor y predicción.
- DONE RBX-339 · Caída de jinete o huevo, chapuzón, breve pausa, retorno seguro y protección. Resolver una sola vez frente a captura simultánea.
- DONE RBX-340 · Bots con rutas seguras, rescate tras empujón y retorno a su zona. Catarinas con patrulla en tierra y reaparición si caen.
- DONE RBX-341 · Probar caídas simultáneas, atribución de empujón, desconexión, bordes, controles y rendimiento.

## F · Combate y movimiento

- DONE RBX-342 · Picada con impulso inicial.
- DONE RBX-343 · Animación, cámara y sonido de picada.
- DONE RBX-344 · Seguimiento del objetivo en movimiento.
- DONE RBX-345 · Impacto y rebote de jinetes.
- DONE RBX-346 · Combos aéreos mixtos.
- DONE RBX-347 · Puntos, texto y sonido de cadena.
- DONE RBX-348 · Circuitos de catarinas.
- EN PRUEBA RBX-349 · Precisión del aterrizaje con mando en RBX-107 y comparación de picada por toque y botón en RBX-436. Revisar rebotes y combos con jugadores nuevos.

## G · Poderes

- DONE RBX-350 · Absorción al equipar.
- DONE RBX-351 · Identidad visual del huevo y del poder.
- CONSOLIDADO RBX-352 · La ayuda animada existe en PowerChoice. Validar que aparece una sola vez al cambiar a un poder desconocido en RBX-354.
- DONE RBX-353 · Recordar descubrimientos.
- EN PRUEBA RBX-354 · Observar si se entiende el poder antes de que termine la demostración. Primer equipamiento directo, ayuda solo al elegir uno nuevo y sin repetición al recuperarlo.

## H · Peligros y portales

- DONE RBX-355 · Inmersión y oportunidad de escape.
- EN PRUEBA RBX-356 · Salpicadura y profundidad.
- DONE RBX-357 · Rebote de lava y segundo contacto.
- DONE RBX-358 · Derrota ambiental.
- DONE RBX-359 · Bots y huevos en peligro.
- DONE RBX-360 · Alejar retorno de la arena.
- DONE RBX-361 · Activación intencional.
- DONE RBX-362 · Recuperación y accidentes.

## I · Terreno

- DONE RBX-363 · Alturas variables.
- DONE RBX-364 · Pendientes transitables.
- DONE RBX-365 · Reutilizar el kit de Blender del valle.
- DONE RBX-366 · Pasto y flores por sectores.
- DONE RBX-367 · Viento y reacción cercana.
- EN PRUEBA RBX-368 · Colinas y montañas.
- DONE RBX-369 · Transiciones de playa.
- EN PRUEBA RBX-370 · Oleaje y espuma.
- DONE RBX-371 · La escena activa sectores cercanos, reduce frecuencia por distancia y retira efectos fuera de alcance. Medición regional en RBX-383 y 386.

## J · Archipiélago

- DONE RBX-372 · Separar regiones.
- DONE RBX-373 · Bosque y exploración.
- EN PRUEBA RBX-374 · Ascenso de montaña. Siete escalas verificadas por simulación, falta prueba manual.
- DONE RBX-375 · Isla Perdida al nivel del mar.
- DONE RBX-376 · Travesía y escalas.
- DONE RBX-377 · Gruta principal en Isla Perdida.
- EN PRUEBA RBX-378 · Lago y rutas alternativas. Cruce y salida lateral verificados por simulación, falta prueba manual.
- DONE RBX-379 · Tesoro y adorno de nido.
- DONE RBX-380 · Cueva introductoria.
- DONE RBX-381 · Retorno y puntos seguros.
- EN PRUEBA RBX-382 · Seis rutas simuladas. Falta completar la vuelta con mando sin saltos entre regiones.

## K · Rendimiento

- EN PRUEBA RBX-383 · Repetir las diez zonas de Ruinas y coliseo con la vegetación y el agua actuales. Comparar p95 y memoria frente a la referencia de 59.94 FPS.
- DONE RBX-384 · Sectores activos.
- CONSOLIDADO RBX-385 · Coste de vegetación y agua incorporado a la medición regional de RBX-383.
- EN PRUEBA RBX-386 · [Cuatro visitas a la gruta](roblox/RENDIMIENTO.md#ruinas-y-coliseo) en Studio. Falta sesión prolongada.
- DONE RBX-387 · Cuatro clientes en Studio.
- EN PRUEBA RBX-388 · En el piloto RBX-295, medir inicio, gruta y arena en teléfono y tableta físicos con cuatro jugadores. Conservar FPS, p95 y memoria por dispositivo.

## G · Elección de poder

- DONE RBX-389 · Elección entre dos iconos con nombre, sin vencimiento.
- DONE RBX-390 · LB/Y, R/Q o toque sobre el poder deseado.
- DONE RBX-391 · Viento equipa automáticamente.
- DONE RBX-392 · Repetir recarga la barra.
- DONE RBX-393 · Conservar al escapar y explorar.
- DONE RBX-394 · Usos de exploración.
- DONE RBX-395 · Elecciones simultáneas con número de captura verificadas en Studio en RBX-438. Luau cubre elección antigua, sustitución, recarga y conservación.

## A · Guardado fiable

- DONE RBX-396 · Carga explícita antes de jugar y reintento automático.
- DONE RBX-397 · Bono del cristal una vez por perfil, incluso al perder una respuesta.
- DONE RBX-398 · Reintentos y drenaje de escrituras al salir o cerrar.
- DONE RBX-399 · Una sesión escritora por cuenta con vencimiento y protección contra guardados tardíos.
- DONE RBX-400 · Mostrar problemas de guardado fuera del nido.
- DONE RBX-401 · Evitar escrituras redundantes y enviar el perfil solo a su dueño.

## B · Volver a la isla

- DONE RBX-402 · Conservar música, efectos, vibración y cámara automática.
- DONE RBX-403 · Recordar las acciones aprendidas y conservar la ayuda manual.
- DONE RBX-404 · Dar la bienvenida al regresar con el nido recuperado.
- DONE RBX-405 · Mostrar puntos históricos, mejor combo y descubrimientos.
- DONE RBX-406 · Permitir que cada amiga recoja sus propios tesoros de exploración.

RBX-396 a 406 implementados y comprobados en local. [Contrato y límites](roblox/MVP.md#contrato-de-guardado-local-y-publicado).

## C · Mi nido

- DONE RBX-407 · Elegir entre ocho terrenos del jardín desde el menú inicial. Mostrar una vista previa y validar disponibilidad en servidor.
- DONE RBX-408 · Recuperar el terreno favorito. Si está ocupado, asignar uno temporal sin sobrescribir la preferencia ni desplazar a otra persona.
- DONE RBX-409 · Previsualizar y equipar un adorno por nido con desbloqueos por progreso existente.

## D · Piloto privado de guardado y nidos

Requiere autorización. Se reutilizan RBX-195 (persistencia entre servidores), RBX-294 (acceso privado) y RBX-295 (partidas con amigas en dispositivos reales). Probar dos favoritas iguales y el regreso cuando se libere el terreno. Este bloque termina en D. Las fases de combate y movimiento pertenecen a otro incremento.

## Interfaz móvil · A · HUD

- DONE RBX-410 · Iconos escalables compartidos.
- DONE RBX-411 · Indicador continuo de vuelo sin cifra.
- DONE RBX-412 · Cinco cristales por poder.
- DONE RBX-413 · Distinguir agotamiento, bloqueo y potenciación.
- DONE RBX-414 · Puntos, rango y nido según contexto.
- DONE RBX-415 · Márgenes y posiciones adaptables.

## Interfaz móvil · B · Controles

- DONE RBX-416 · Botones con iconos.
- DONE RBX-417 · Acción con el poder equipado.
- DONE RBX-418 · Picada, huevo y construcción contextuales.
- DONE RBX-419 · Retirar etiquetas al aprender la acción.
- DONE RBX-420 · Distribución para teléfono y tableta.

## Interfaz móvil · B.1 · Picada táctil experimental

- DONE RBX-431 · Separar toque breve y giro de cámara.
- DONE RBX-432 · Selección por proximidad al dedo.
- DONE RBX-433 · Señal de objetivo alcanzable.
- DONE RBX-434 · Lanzar la picada hacia un punto inicial sin perseguir al rival.
- DONE RBX-435 · Conservar validación del servidor y física común.
- EN PRUEBA RBX-436 · Comparar precisión, facilidad y rendimiento en local y luego en dispositivo real.

## Interfaz móvil · C · Claridad en partida

- DONE RBX-421 · Un solo aviso principal con prioridad para peligro y acciones urgentes.
- DONE RBX-422 · Dos poderes por icono y nombre, con atajo según dispositivo.
- DONE RBX-423 · Distinguir huevo protegido, captura y objetivo de picada.
- DONE RBX-424 · Concentrar puntos y combos sin tapar la trayectoria.
- DONE RBX-425 · Pistas por oportunidad de acción y progreso aprendido.
- DONE RBX-426 · Compartir colores, iconos, tipografía y transiciones de partida.

## Interfaz móvil · D · Menús y accesibilidad

- DONE RBX-427 · Inicio con acción principal, identidad y siguiente meta según progreso.
- DONE RBX-428 · Nido con vista previa, terreno y adorno en ambos sentidos, aplicar o descartar.
- DONE RBX-429 · Ajustes y ayuda según controles, con retorno al foco anterior.
- DONE RBX-430 · Revisar tamaños, navegación y rendimiento en varias resoluciones locales.

## Estabilización local · Incremento 1

- DONE RBX-437 · Comparar servidor y cuatro clientes de Studio, foco, pasos, entregas, FPS y p95.
- DONE RBX-438 · Dos parejas de combate programadas. Comparación de capturas, puntos, huevo y poderes por paso de servidor, con elecciones enviadas desde los clientes.
- DONE RBX-439 · Cuatro clientes, salida, bot y cuarto cliente nuevo en la misma plaza. Retorno del mismo perfil comprobado por separado en Luau. Con cuentas reales queda en RBX-295.
- EN PRUEBA RBX-440 · Medir memoria, instancias y pausas durante una sesión prolongada. Descanso heredado corregido. Pendiente aislar las 271 instancias adicionales por recambio en Studio frente a un lugar vacío.
- DONE RBX-441 · Seis entradas consolidadas con destino explícito. Validaciones físicas, piloto privado y guardado entre servidores siguen abiertos.
- DONE RBX-442 · Amanda Patata. Acertijo cooperativo, presentación con voz local y texto, baile con tropiezo y patata dorada para el nido. Validado en Luau y Studio individual. Pendiente audio publicado si se autoriza.

### Vegetación del valle · Fase A

- DONE RBX-443 · Referencia de la vegetación actual con cámara fija, tiempo por cuadro y FPS.
- DONE RBX-444 · Franjas de Terrain con viento en el Jardín de vuelo.
- DONE RBX-445 · Malla de planos cruzados en Blender con textura local y canal alfa.
- DONE RBX-446 · Comparar a ras de suelo y en picada, revisar legibilidad y repetir la referencia.

### Vegetación, agua y caldera · Fases B a E

- DONE RBX-447 · Terrain local en las dos islas.
- DONE RBX-448 · Altura 0.11, tono verde primavera y viento suave.
- DONE RBX-449 · Segmentos deterministas con ruido a dos escalas.
- DONE RBX-450 · Reservas para caminos, portales, nidos, plataformas, catarinas, coleccionables y secreto.
- DONE RBX-451 · Valle, praderas de Corona e Isla Perdida revisados en Studio.
- DONE RBX-452 · Flores reexportadas sin hojas triangulares, retirados el balanceo manual y el piloto descartado.
- DONE RBX-453 · Agua nativa en costa y cinco pozas.
- DONE RBX-454 · Ajustes de oleaje, transparencia y color.
- DONE RBX-455 · Fondos sumergidos, orillas recortadas y franjas de profundidad.
- DONE RBX-456 · Espuma, bruma, burbujas y cruce del arroyo.
- DONE RBX-457 · Verificadas reglas de agua, huevo, bot y recuperación en Luau.
- DONE RBX-458 · Mar completo y verificación local de la línea de agua.
- DONE RBX-459 · Caldera de lava agrietada y basalto.
- DONE RBX-460 · Fisuras incandescentes y pulsos de luz en las burbujas.
- DONE RBX-461 · Humo, ceniza luminosa y siete respiraderos.
- DONE RBX-462 · Se mantienen rebote, ventana de calor y segundo impacto. Verificados en Luau.
- DONE RBX-463 · Muestras de FPS, p95 y memoria total de Studio.
- DONE RBX-464 · Radio de detalle reducido en niveles gráficos manuales 1 a 3.
- DONE RBX-465 · Retirados la superficie plana del mar, discos de peligro opacos y actualización de pasto por CPU.
- DONE RBX-466 · Capturas locales y comparación en RENDIMIENTO.md. Pendiente validación en hardware móvil.
