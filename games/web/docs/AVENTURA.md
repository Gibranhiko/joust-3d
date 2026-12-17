# Aventura libre · después de cámara y asistencia

Implementada en la arena web. Se mantienen siete bots. El jugador decide cuándo terminar desde pausa. La clasificación se congela en ese momento.

## Exploración y vestidor

- EGG-301 · En portada, abre Vestidor y pulsa cada opción para cambiar el aspecto o el gesto. G o Y en tierra activa el gesto. Moverse, despegar o usar un poder lo interrumpe.
- EGG-401 · Cuatro huevos morados en tierra y tres en plataformas. Cada hallazgo se conserva entre visitas. El séptimo desbloquea el Huevo solar como octava pieza y adorno de Alba, sin puntos extra.

## EGG-1001 · Conservar lo ganado

Como jugador quiero poder cerrar la pestaña y encontrar mis recompensas al volver.

- Guardar al ganar plumas, al pausar y al terminar. Si hay otros cambios, guardar cada 30 segundos de juego activo. Intentar guardar al ocultarse la página.
- Recargar conserva lo confirmado. Reintentar, volver al menú o recibir una escritura atrasada no vuelve a sumar premios. Recuperar el progreso sin reconstruir posiciones, poderes ni bots.
- Confirmar el guardado solo al completar la transacción. Si falla, permitir seguir jugando, avisar y ofrecer reintento al terminar. Probar perfiles anteriores y copias v1.

## EGG-1002 · Explorar y combatir a mi ritmo

Como jugador quiero recorrer la isla sin que una alarma interrumpa mi ruta. Depende de EGG-1001.

- Jugar abre directamente la isla con siete bots, poderes, modo huevo, reapariciones ilimitadas y reposición gradual de plumas y cristales.
- Cruzar los cinco minutos no reinicia la isla, acelera la música ni abre resultados. Retirar del HUD y la ayuda las referencias al límite. Conservar los tiempos de huevo, protección y recarga.
- Medir tiempo activo desde Jugar, incluido el modo huevo. Excluir portada, pausa, ajustes y resumen. La cámara lenta no acorta la duración registrada.

## EGG-1003 · Elegir cuándo terminar

Como jugador quiero saber quién iba ganando cuando decidí cerrar mi aventura. Depende de EGG-1001 y EGG-1002.

- Pausa ofrece Continuar, Ajustes, Terminar aventura y Volver al menú. Cancelar conserva la partida. Sustituir las salidas que descartan recompensas.
- Terminar congela el marcador y muestra líder o empate, posición personal, puntos, derribos, huevos, escapes, plumas, cristales y duración. Ambas salidas guardan por la misma ruta. Volver al menú omite el resumen.
- Jugar de nuevo inicia otra sesión con marcador, objetivos y duración en cero. El perfil retiene sus premios. Ninguna salida declara éxito si el guardado falla.

## EGG-1004 · Disputar la corona

Como jugador quiero ver mi posición y reconocer al Rey de la isla mientras vuelo. Depende de EGG-1002. Compartir el cálculo de clasificación con EGG-1003.

- Mostrar arriba puesto, puntos y plumas de la sesión. La portada conserva el total histórico. Tab y View abren la tabla completa.
- Sin puntos nadie lleva corona. Con primer lugar único, la corona sigue al líder y derribarlo mantiene el bono vigente. Avisar una vez al tomar el liderato.
- Propuesta de empate en cabeza con puntos positivos. Compartir el primer puesto, suspender corona y bono hasta desempatar y mostrar empate en el resumen. Evitar decidir por orden de la lista.

## EGG-1005 · Tener retos sin presión

Como explorador quiero metas que pueda ignorar sin perder nada. Depende de EGG-1002.

- Contar diez plumas, cinco derribos y un escape como huevo con las estadísticas de sesión. Mostrar el avance en pausa y una señal discreta al completar cada reto por primera vez.
- Completar los tres permite seguir jugando. Sin caducidad, penalizaciones, premios duplicados ni panel fijo sobre el aterrizaje.

## EGG-1006 · Ver mi progreso entre visitas

Como jugador quiero conservar experiencia aunque mi posición se reinicie. Depende de EGG-1001.

- Probar un punto de experiencia por punto obtenido. Guardar solo el incremento pendiente y mostrar lo ganado en el resumen. No otorgar experiencia por tiempo inactivo.
- Una nueva aventura conserva la experiencia y empieza sin ventaja competitiva. Dejar niveles, tienda y desbloqueos para otro incremento.
