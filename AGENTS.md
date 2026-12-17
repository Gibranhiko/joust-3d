# Eggbound

- Lee PROJECT.md al iniciar. Prioriza ahorrar contexto. Responde en español breve. Evita repetir planes aprobados.
- Si hay ticket, busca solo su línea en docs/BACKLOG.md. Para ubicar código usa `npm run -s context -- <tema>` o `impact <símbolo>`. Lee rangos concretos. No precargues el mapa, las skills ni el historial.
- Elige la especialidad pertinente en .agents/skills. Si no aparece en el catálogo, consulta directamente su SKILL.md. Abre docs/REFERENCES.md solo para profundizar.
- Cuestiona complejidad sin beneficio jugable. Preserva el resto de la experiencia y el modo local. Evita refactors ajenos.
- Al crear o extraer reglas, sigue [Módulos portables](docs/ARCHITECTURE.md#modulos-portables). Usa datos simples y deja motor, plataforma y almacenamiento fuera de la regla.
- Verifica proporcionalmente. Para código del juego usa typecheck, build y prueba del comportamiento afectado. Explicita lo pendiente. Consulta docs/QUALITY.md para revisar un incremento.
- Actualiza solo decisiones, ticket y mapa afectados. Git local sin protocolo obligatorio de PR, CI ni suites nuevas.
