# Flujo de trabajo de Folio

## Fuentes de verdad y aprobaciones

- Obsidian es la fuente de verdad para necesidad, criterios de aceptación, spec y estado de la tarea. GitHub es la fuente de verdad para commits, checks y discusión del PR. El código vive en el worktree de la tarea.
- La nota de funcionalidad validada por Juanlu es el handoff de producto. La spec técnica debe ser aprobada por Juanlu antes de implementar.
- La aprobación de la spec autoriza a Developer a implementar las tareas listadas en ramas aisladas y, tras las comprobaciones, abrir un draft PR por tarea. No autoriza el merge.
- QA y Juanlu revisan cada PR. El merge requiere las dos aprobaciones explícitas y todos los checks requeridos en verde.
- Orchestrator mantiene las notas y coordina handoffs; no inventa requisitos, reglas financieras ni aprobaciones.

## 1. Entrada desde Obsidian

- Trabaja desde una tarjeta en `Notes/Folio/Tasks/`. Confirma que enlaza una funcionalidad aprobada, expresa objetivo, alcance, criterios verificables, dependencias y responsable.
- `READY` para desarrollo significa que Juanlu aprobó la spec y que la tarea no tiene bloqueos. El estado por sí solo no inicia trabajo ni sustituye la aprobación de la spec.
- Si faltan reglas de producto, diseño o financieras, deriva la pregunta a Product/Designer y espera la decisión de Juanlu cuando sea necesaria. No conviertas una incógnita en requisito técnico.
- Orchestrator asigna la tarea y comprueba que las dependencias estén resueltas o explícitamente ordenadas.

## 2. Spec técnica y descomposición

- Developer crea la spec en `Notes/Folio/Specs/<slug>.md` a partir de `Notes/Folio/Templates/Plantilla spec técnica.md`.
- La spec enlaza la tarjeta y la nota de funcionalidad e incluye objetivo, alcance y exclusiones, criterios de aceptación, decisiones técnicas, límites/riesgos, dependencias, plan de pruebas y tareas ordenadas.
- Divide el trabajo en tareas verticales, pequeñas y verificables. Cada tarea tiene identificador, resultado esperado, criterios, pruebas y dependencias. Cada tarea se entrega con su propio PR; no abras un PR por cada clase o archivo.
- QA revisa que los criterios sean comprobables y que el plan cubra riesgos relevantes. Product valida reglas financieras; Designer valida flujos/estados cuando hay UI.
- Juanlu revisa y aprueba la spec. Registra la decisión en Obsidian y mueve a `READY` las tarjetas autorizadas.

## 3. Rama y worktree por tarea

- Cada tarea de código usa un worktree y una rama propios bajo `/Users/juanlu/Dev/side-projects/folio-worktrees/<slug>/`.
- Crea cada rama desde el `origin/main` actualizado. Usa `feature/<slug>` para funcionalidades, `fix/<slug>` para defectos y `chore/<slug>` para mantenimiento.
- Una tarea que dependa de cambios aún sin integrar espera a que la tarea previa se fusione, salvo que la spec documente una estrategia de integración distinta.
- Nunca edites, hagas commit ni fusiones directamente en `main`. No limpies ni descartes cambios preexistentes del usuario.
- Comprueba `git status` antes de preparar el worktree. Si hay trabajo local existente, déjalo intacto; si la tarea depende de ese trabajo, registra el bloqueo y pide una decisión sobre cómo preservarlo.
- Antes de empezar, comprueba el estado del worktree, la rama, la tarjeta y los criterios específicos de la tarea.

## 4. Implementación

- Sigue la spec aprobada, `.claude/guidelines/architecture.md`, `.claude/guidelines/testing.md` y `.claude/context/financial-domain.md`.
- Implementa una tarea/vertical slice cada vez. Para reglas de dominio y casos de uso, aplica TDD: escribe una prueba de comportamiento, confirma que falla por la razón esperada, implementa lo mínimo, confirma que pasa y refactoriza manteniendo verde.
- Elige el nivel de prueba según el límite: dominio/caso de uso en el paquete del agregado con fakes; adaptador y migración con integración; flujo/interacción propia de SwiftUI con prueba de UI o verificación manual documentada cuando no sea automatizable.
- No añadas código de producción sin una necesidad trazable a la spec. Actualiza el checklist de la tarea al completar cada comportamiento.
- Si durante el trabajo cambia el alcance o una regla de negocio, detente en la parte afectada, documenta la pregunta y pide decisión; no amplíes la spec por cuenta propia.

## 5. Verificación y autocontrol

- Mientras iteras, ejecuta las pruebas afectadas. Antes del PR, ejecuta la suite completa disponible para los paquetes/targets afectados y los chequeos de formato configurados.
- Usa los comandos definidos en `README.md`, el manifiesto Swift Package o el scheme Xcode vigente; no inventes un comando para un target que todavía no exista. Si el entorno impide una comprobación, registra el motivo y el alcance no verificado.
- Antes de abrir el PR, ejecuta `git fetch origin`; si `origin/main` ha avanzado, actualiza la rama con rebase en el worktree, resuelve conflictos y vuelve a ejecutar las comprobaciones afectadas.
- Revisa el diff completo frente a la spec: alcance, errores, accesibilidad/UI cuando aplique, migraciones/datos, secretos y archivos accidentales. Registra comandos y resultados reproducibles.
- Si un mismo fallo sigue sin resolverse tras dos ciclos de diagnóstico/corrección, informa evidencia, intentos y opciones; no ocultes el fallo ni continúes indefinidamente.

## 6. Draft PR

- Implementación y apertura del PR son fases distintas. Tras completar y revisar localmente la tarea, crea un PR en borrador desde su rama, usando `.github/pull_request_template.md`.
- El PR enlaza la tarjeta de Obsidian, la spec y la tarea; resume el cambio y su impacto; incluye criterios cubiertos, comandos y resultados de pruebas, riesgos/no verificado y capturas para cambios visuales.
- Usa commits y título de PR con Conventional Commits (`tipo(ámbito): resumen`); cada commit creado por el agente lleva el trailer de coautoría configurado para OpenBot.
- Cuando autocontrol y checks estén completos, marca el PR como listo para revisión y solicita las revisiones requeridas. Actualiza Obsidian con rama, worktree, enlace al PR, estado y comprobaciones; entonces mueve la tarjeta a `IN REVIEW`.

## 7. Revisión y cambios

- QA revisa de forma independiente cada criterio de aceptación, riesgos de regresión y pruebas. Juanlu revisa alcance, comportamiento y decisiones. Product valida discrepancias de cálculo; Designer revisa el resultado visual cuando corresponda.
- No solicites aprobación final mientras haya checks requeridos fallidos, comentarios abiertos o criterios sin evidencia.
- Para cambios solicitados, Developer corrige en la misma rama, actualiza el PR, vuelve a ejecutar las comprobaciones afectadas y pide nueva revisión. Obsidian vuelve a `IN PROGRESS` durante la corrección y regresa a `IN REVIEW` al entregar.
- QA deja recomendación y evidencia. Juanlu registra su aprobación explícita en el PR o en el handoff acordado. Ninguna aprobación se infiere del silencio o del estado Kanban.

## 8. Merge y cierre

- Solo después de las aprobaciones explícitas de QA y Juanlu, checks verdes y comentarios resueltos, Developer puede fusionar el PR. Nunca se integra directamente a `main`.
- Usa squash merge cuando el repositorio lo permita; si GitHub no lo habilita, sigue el método de merge configurado en el repositorio.
- Tras el merge, QA verifica en la rama integrada los criterios que requieren validación conjunta. Orchestrator actualiza Obsidian con PR fusionado, fecha/commit, verificaciones y enlaces.
- Marca la tarea `DONE` solo cuando el PR está fusionado y sus criterios están verificados. La funcionalidad se completa cuando todas las tareas de su spec están fusionadas y Product/QA confirman los criterios de aceptación aplicables.
- Retira el worktree solo si el PR está fusionado y el worktree está limpio; conserva cualquier cambio no integrado y avisa a Juanlu.

## Estados Kanban

- `BACKLOG`: idea o definición/spec incompleta, sin autorización para implementar.
- `READY`: spec aprobada, responsable y criterios claros, dependencias resueltas.
- `IN PROGRESS`: trabajo activo en el worktree asignado.
- `IN REVIEW`: PR marcado listo para revisión, checks y handoff registrados.
- `BLOCKED`: dependencia, decisión, acceso o comprobación impide avanzar; documenta qué falta y quién debe resolverlo.
- `DONE`: PR fusionado y criterios de aceptación verificados.

Transiciones ordinarias: `BACKLOG → READY → IN PROGRESS → IN REVIEW → DONE`. Los cambios solicitados vuelven a `IN PROGRESS`; un bloqueo puede aparecer desde cualquier estado activo y vuelve al estado anterior cuando se resuelve.

## Origen

Adaptación del flujo de desarrollo de `/Users/juanlu/Dev/OLA/ola-backend-tribe/.ai/guidelines/workflow.md` y de las decisiones de [[Workflow Software Factory]] y [[Arquitectura y Stack]]. Se conserva el TDD, la separación implementación/PR, la validación final y el control de revisiones; los comandos y niveles de prueba se ajustan a Swift, SwiftUI y los targets reales de Folio.
