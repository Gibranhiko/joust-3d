# Cámara y asistencia de picada

EGG-1106 disponible para probar. EGG-1101 a 1105 siguen pendientes salvo el selector de cámara. Como jugador quiero recorrer la isla con el stick izquierdo, mirar alrededor cuando quiera y decidir a quién atacar. La cámara sigue a mi personaje incluso sin rivales. La ayuda de puntería solo interviene al atacar.

## EGG-1106 · Seguimiento general en tercera persona

Como jugador quiero que la cámara se acomode al avanzar sin tener que corregirla en cada curva.

| Situación | Comportamiento esperado |
|---|---|
| Caminar o correr | Seguir con suavidad desde atrás. Al avanzar de forma sostenida, orientar la vista gradualmente hacia el recorrido. |
| Detenerse, retroceder o desplazarse de lado | Conservar el ángulo elegido. Evitar vueltas de 180° y giros continuos al mantener una dirección lateral. |
| Despegar, aletear y volar | Dejar aire delante. Amortiguar el vaivén vertical de cada aleteo. En ascenso vertical conservar el rumbo horizontal. |
| Planear, descender o aterrizar | Mostrar el suelo y anticipar el destino. Interpolar la altura de la vista al tocar tierra sin saltos de zoom. |
| Dash, rebote o empujón | Seguir la posición sin tomar el impulso involuntario como nuevo rumbo. |
| Huevo y reaparición | Mantener visible el huevo al salir disparado, conservar su encuadre bajo y suavizar los brincos. Retomar la vista del ave progresivamente. |

- Ratón, Q/E y stick derecho tienen prioridad inmediata en ambos ejes disponibles. Ignorar deriva del mando. Al soltar, esperar antes de recentrar y hacerlo solo si vuelve a haber avance intencional. Quieto se puede mirar indefinidamente. R3 o C centran por el arco más corto en 0,22 a 0,40 s. Girar manualmente interrumpe la transición.
- La versión de prueba usa 1,5 s de espera y un máximo de 45°/s. Mantener distancia amplia, corregir obstrucciones y recuperar la distancia de forma gradual. Nunca girar hacia otro jugador por proximidad.
- Al sostener una dirección, la propia corrección de cámara no debe curvar la trayectoria. Pausa y menús suspenden el seguimiento. Al volver se conserva la orientación.

## EGG-1101 · Selección de objetivo

Como jugador quiero identificar al rival al que puedo caerle encima sin tener que seleccionarlo con otro botón.

- Reutilizar los filtros de altura, protección, contacto reciente y obstáculos. Priorizar cercanía al cruce previsto y dirección elegida. Estabilizar la selección cuando dos rivales se cruzan.
- Al iniciar la picada, mantener un solo candidato. Si queda bloqueado, protegido o fuera de alcance, soltarlo sin saltar al siguiente durante ese ataque.

## EGG-1102 · Predicción visual

Como jugador quiero ver dónde voy a caer antes de comprometerme. Depende de EGG-1101.

- Proyectar sobre la primera superficie alcanzable. Para valorar un pisotón, estimar la separación al cruzar la altura del rival. Compartir los umbrales de combate normal y picada.
- Distinguir proyección libre, aproximación y cruce probable mediante forma y color. Usar un único aviso suave al entrar en alcance. Evitar parpadeos y no tapar la zona de descenso. Validar sin sonido.

## EGG-1103 · Corrección suave

Como principiante quiero corregir un error pequeño sin perder el control del ataque. Depende de EGG-1101 y EGG-1102.

- Solo el jugador humano en picada normal, descendiendo y apuntando hacia un candidato válido, recibe ayuda horizontal. Sin dirección inicial, en exploración, Meteorito, Dash, Tornado o modo huevo, la corrección es cero.
- Probar una mezcla del 10 % al aproximarse y hasta el 25 % al estar bien alineado. Limitar el giro por segundo. Conservar velocidad vertical, límite horizontal y radios originales. Sin teletransporte ni persecución tras una evasión.
- Al dirigir el movimiento en contra, soltar la picada o invalidarse el objetivo, cancelar en el siguiente paso. Un roce sigue rebotando y el rival puede esquivar.

## EGG-1104 · Encuadre de ataque

Como jugador quiero ver al rival durante la caída sin perder de vista el suelo. Depende de EGG-1106 y EGG-1101.

- Ajustar la inclinación de picada existente, sin sumar dos correcciones verticales ni girar lateralmente hacia el enemigo. Ante movimiento manual ceder el control. Al terminar el ataque volver al seguimiento normal con suavidad.

## EGG-1105 · Preferencias independientes

Como jugador quiero escoger cuánta ayuda recibo sin cambiar los controles.

- En Ajustes, ofrecer cámara automática sí/no y asistencia de picada desactivada, suave o intensa. Probar por defecto seguimiento activo y picada suave. Topes experimentales de corrección del 0 %, 25 % y 45 %.
- Con cámara automática desactivada, conservar seguimiento de posición, giro libre y R3. Con asistencia desactivada conservar la proyección informativa. Guardar preferencias locales y comprobar las combinaciones con teclado y mando.
