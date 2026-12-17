# Combate

El aro actual en draw indica proximidad horizontal. [EGG-1101 a 1103](../ASISTENCIA.md) proponen anticipar el cruce y ayudar antes del contacto. Repetir los casos de referencia con idénticas trayectorias para verificar que la ayuda no modifica el veredicto de colisión.

duel filtra protección y contactos recientes, consulta obstáculos y entrega distancias relativas a resolveContact. arena.ts aplica el resultado. resolveShock resuelve el área del meteorito por separado. Consultar valores actuales con npm run -s context -- balance.

Casos de referencia de EGG-102. Usar separación vertical de 2.55 a 2, velocidad vertical −3, jinete en el aire y separación horizontal constante.

| Separación | Picada | Bloqueo | Resultado |
|---|---|---|---|
| 0 | No | No | stomp |
| 1.45 | No | No | stomp |
| 1.85 | No | No | bounce |
| 1.85 | Sí | No | stomp |
| 0 | No | Sí | none |

Comparación con 8f6b795 en 10 056 contactos simulados, sin diferencias en resultado ni respuesta de los jinetes.

Tornado, Meteorito y Dash comparten un slot. pickup deja pending si active sigue en curso. equip reemplaza y reinicia cd. Revisar draw y powerArt cuando el icono anterior persista.
