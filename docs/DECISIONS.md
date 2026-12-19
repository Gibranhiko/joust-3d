# Decisiones vigentes

- Roblox es la plataforma principal. Un monorepo mantiene el prototipo web ejecutable y aislado.
- Studio, Luau y Rojo para el juego. Blender para los modelos. La isla y las 18 plataformas se construyen localmente al iniciar la experiencia.
- El servidor calcula las reglas. Cliente y servidor usan la misma geometría lógica. Los cambios de cámara y animación son locales.
- Se separan los puntos de la sesión y el historial personal. El servidor reserva un perfil por UserId con DataStoreService en servidores publicados. Guarda el progreso, el récord de combo, los descubrimientos, las pistas aprendidas y los ajustes. Solo el dueño recibe el perfil. El servidor valida los premios y decide la ubicación del nido. Studio usa memoria local y descarta el perfil al cerrar el servidor. Se mantienen independientes los perfiles web.
- Los recursos originales permanecen en el repo. Subir modelos, audio o el juego a Roblox requiere revisión previa. No hay gastos ni publicación en el MVP local.
- Cada cuenta conserva un terreno preferido y un adorno. La ocupación es local al servidor y se resuelve al entrar. El cliente solo previsualiza. El servidor valida la elección antes de jugar y comunica la ubicación efectiva y el adorno a los visitantes.
- Medir la respuesta del control, la aceleración y el tiempo de fotograma por separado. Se predice el movimiento del jinete propio con la misma física que usa el servidor. Se conservan los 20 Hz de replicación mientras se mide la fluidez. El servidor conserva la autoridad sobre impactos, huevos, poderes y puntos.
