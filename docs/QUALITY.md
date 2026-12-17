# Revisión breve

Para [cámara y asistencia](ASISTENCIA.md), comparar en la misma ruta la cámara actual, el seguimiento solo y finalmente la ayuda de picada.

- Recorrer una curva a pie, correr, despegar, volar, aterrizar y escapar como huevo. Contar correcciones manuales y pérdidas de vista. Probar también sin rivales.
- Mirar atrás en reposo, retroceder y mantener desplazamiento lateral. Comprobar que el recentrado no cambia el rumbo ni pelea con el ratón, Q/E o stick derecho. Repetir a 30 y 60 FPS.
- Probar un rival quieto, dos cruzándose, una evasión y una plataforma interpuesta. Registrar intentos, aciertos, cambios de blanco involuntarios y cancelaciones. Preguntar al jugador si sintió que dirigió la caída.

Para [Aventura libre](AVENTURA.md), repetir estos casos al cambiar las reglas.

- Cruzar los cinco minutos en modo huevo. Comprobar que la sesión continúa, la eclosión funciona y la pausa excluye tiempo del resumen.
- Guardar tres plumas, recoger dos más, repetir el guardado y reenviar el primero. Tras recargar deben quedar cinco. Interrumpir otra escritura y comprobar que el último avance confirmado sigue disponible.
- Probar empate inicial, líder único, empate con puntos y nuevo líder. Comparar corona, bono, tabla y resumen.
- Probar ambas salidas y su cancelación con teclado y mando. Simular un fallo, reintentar y volver a jugar. Verificar premios una sola vez y objetivos reiniciados.

Usa solo las filas afectadas. Marca verificado con evidencia, problema reproducible o pendiente. Las metas siguientes aún requieren medición.

| Área | Comprobación |
|---|---|
| Entrada | Tecla y mando estándar, reposo y pulsaciones rápidas. Entrada disponible en el siguiente paso de simulación elegible |
| Lectura | Objetivo visible al descender, poder reconocible sin audio ni depender solo del color |
| Combate | Descenso centrado, roce lateral, obstáculo, escape y cambio de poder |
| Rendimiento | Anotar equipo, navegador y resolución. Tras calentar, 60 s con siete bots y efectos. Objetivo 60 FPS, presupuesto 16.7 ms. Registrar p95 de tiempo de cuadro |
| Recursos | Tres reinicios. Comparar memoria y renderer.info tras estabilizar, sin crecimiento sostenido ni errores nuevos |
| Progreso | Cuando exista, recargar y reintentar sin pérdida confirmada ni duplicados |
| Sensación | Observar una partida sin instrucciones. Anotar dónde se confunde y si quiere repetir |

`npm run typecheck` y `npm run build` verifican integración. El script test histórico es un marcador vacío. La diversión requiere prueba humana.

## Verificación local de Aventura libre

- Chrome con Radeon 780M a 1120×630. Tras dos segundos de calentamiento, 8494 cuadros en 60 segundos, intervalo p95 de 7,1 ms. Siete bots y jugador quieto. Dos guardados periódicos. Falta medir combate intenso.
- Tiempo adelantado a 5:07, empate, cancelar cierre, otra aventura, salida directa, migración de datos v1, reintento tras fallo y recarga. Siete hallazgos por posición simulada, Huevo solar y vestidor persistentes.
- Iframe local a 960×540 con foco, reproducción de audio y progreso tras recarga. Mando estándar simulado en el portátil. Pendientes mando físico, iframe privado de itch.io y recorrido humano de los siete escondites.

## Salas en localhost

Dos clientes coincidieron en 222 pasos observados, diez con huevo en juego. Dos ventanas de Chrome y dos clientes HTTP llenaron una sala. La quinta conexión quedó fuera, el creador salió y el segundo pudo terminar y volver a jugar solo. Dos perfiles independientes sincronizaron tres aventuras sin repetirlas y la prueba de perfiles incompatibles conservó ambos historiales. Pendientes dos equipos físicos, mando físico y el entorno privado de itch.io.
