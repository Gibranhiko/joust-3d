# Decisiones vigentes

- Roblox es la plataforma principal. Un monorepo mantiene el prototipo web ejecutable y aislado.
- Studio, Luau y Rojo para el juego. Blender para los modelos. La isla y las tres plataformas se construyen localmente al iniciar la experiencia.
- El servidor calcula las reglas. Cliente y servidor usan la misma geometría lógica. Los cambios de cámara y animación son locales.
- Identidad de Roblox durante la sesión. El progreso persistente queda para después de probar los controles. Si se incorpora, usará DataStoreService y la identidad de Roblox, independiente de la web. Firebase, Supabase y la vinculación entre plataformas quedan fuera.
- Los recursos originales permanecen en el repo. Subir modelos, audio o el juego a Roblox requiere revisión previa. No hay gastos ni publicación en el MVP local.
- Medir la respuesta del control, la aceleración y el tiempo de fotograma por separado. Se predice el movimiento del jinete propio con la misma física que usa el servidor. Se conservan los 20 Hz de replicación mientras se mide la fluidez. El servidor conserva la autoridad sobre impactos, huevos, poderes y puntos.
