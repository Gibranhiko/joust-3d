# Vuelo

poll captura mando por cuadro. move comparte movimiento de jugador y bots. drain aumenta el gasto sobre altura 15 con términos cuadrático y cúbico. rig en motion anima el modelo. Distinguir impulso de aleteo, velocidad vertical y seguimiento en draw.

Al ajustar, comparar pulsación sostenida y tres toques rápidos con energía completa y agotada. Repetir al despegar de plataforma y bajo cámara lenta.

[EGG-1106](../ASISTENCIA.md) · Consultar con npm run -s context -- camera. cameraInput recoge dirección y giro por cuadro. FollowCamera separa yaw visual de movementYaw al sostener el rumbo. Tras 0,2 s de avance y 1,5 s sin giro manual, orienta la vista hasta 45°/s. R3 o C centran. positionCamera interpola altura, distancia y transición de huevo sin seleccionar rivales. Desactivar Cámara automática en Ajustes conserva giro manual, seguimiento de posición y la inclinación previa de picada.

Verificado en Chrome con pasos de 30 y 60 Hz para la misma diagonal, pausa, recarga del ajuste, escape como huevo y R3 simulado. Falta probar la sensación con jugadores y mando físico.
