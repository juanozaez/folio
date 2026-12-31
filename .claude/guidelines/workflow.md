# Flujo de trabajo de Folio

## Roles y fuentes de verdad

- **Notion** guarda producto, criterios de aceptación y estado (`TODO → DOING → DONE`), con una página por funcionalidad. **GitHub** guarda commits, checks y PR (el PR abierto representa revisión).
- **Juanlu** (Product + Designer) define el objetivo, resuelve dudas y aprueba el merge. **Developer** (agente) implementa, prueba y abre el PR. **QA** es opcional: solo cuando el cambio toca cálculos financieros o migraciones GRDB/SQLite.

## Flujo

1. **Definir (`TODO`):** parte de la página de funcionalidad en Notion con objetivo y criterios de aceptación verificables. La spec técnica en `Notes/Folio/Specs/<slug>.md` es **opcional** (solo para dominio financiero, esquema SQLite/migraciones o flujos nuevos complejos). Si falta una regla de negocio o UI, pregunta a Juanlu antes de implementar.
2. **Rama y código (`DOING`):** crea una rama normal desde `main` (`feature/<slug>`, `fix/<slug>`, `chore/<slug>`); usa worktrees solo para trabajo en paralelo. Nunca hagas commit ni merge directo en `main` ni descartes cambios locales preexistentes. Sigue `architecture.md`, `testing.md`, `swiftui.md` y `.claude/context/financial-domain.md`.
3. **PR:** ejecuta las pruebas de los paquetes/targets afectados y revisa el diff. Abre un **PR normal** (sin Draft PR) con título claro, resumen de qué cambia, cómo se probó y enlace a la página de Notion. Haz rebase solo si hay conflicto o la rama es antigua. Puedes agrupar tareas pequeñas de la misma funcionalidad en un solo PR.
4. **Merge (`DONE`):** si toca finanzas o migraciones GRDB, haz antes un pase rápido de QA. Con tu aprobación explícita y checks en verde, haz squash merge y marca la nota y su checklist como `DONE`.
