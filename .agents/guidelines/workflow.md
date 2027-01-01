# Folio workflow

## Roles and sources of truth

- **Notion** holds product, acceptance criteria and status (`TODO → DOING → DONE`), with one page per feature. **GitHub** holds commits, checks and PRs (an open PR means review).
- **Juanlu** (Product + Designer) defines the goal, answers questions and approves the merge. **Developer** (agent) implements, tests and opens the PR. **QA** is optional: only when the change touches financial calculations or GRDB/SQLite migrations.

## Flow

1. **Define (`TODO`):** start from the feature page in Notion with a goal and verifiable acceptance criteria. The technical spec in `Notes/Folio/Specs/<slug>.md` is **optional** (only for the financial domain, SQLite schema or migrations, or complex new flows). If a business or UI rule is missing, ask Juanlu before implementing.
2. **Branch and code (`DOING`):** create a normal branch from `main` (`feature/<slug>`, `fix/<slug>`, `chore/<slug>`); use worktrees only for parallel work. Never commit or merge directly into `main`, and never discard pre-existing local changes. Follow `architecture.md`, `testing.md`, `swiftui.md` and `.agents/context/financial-domain.md`.
3. **PR:** run the tests of the affected packages or targets and review the diff. Open a **normal PR** filling in `.github/pull_request_template.md`, ready for review from the start: never open it as a draft, and if one is created as a draft by mistake, mark it ready before asking for review. Rebase only on conflict or when the branch is old. You may group small tasks of the same feature into a single PR.
4. **Merge (`DONE`):** if it touches finance or GRDB migrations, do a quick QA pass first. With explicit approval and green checks, squash merge and mark the note and its checklist as `DONE`.

## Language

- Every GitHub artifact is written in **English**: commit messages, branch names, PR and issue titles and bodies, and review comments.
- Repository documentation under `.agents/` is also written in English.
- Notion notes and specs under `Notes/Folio/Specs/` stay in Spanish, since they are the documents Juanlu reads and writes.
