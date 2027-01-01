# Folio

Sigue las guías de ingeniería en `.claude/guidelines/`:

- `architecture.md`: módulos y dependencias.
- `testing.md`: estrategia de pruebas.
- `swiftui.md`: interfaz y estado.
- `workflow.md`: desde la tarjeta/spec de Notion hasta PR, revisión y merge.

El contexto del negocio y dominio está en `.claude/context/`.

Los skills viven en `.agents/skills/<nombre>/SKILL.md` (formato AgentSkills). Se cargan solos: la `description` del frontmatter decide cuándo se invocan, y sus `references/`, `scripts/` y `assets/` se leen solo bajo demanda.

Para tareas de arquitectura usa el skill `swift-architecture-skill` (`.agents/skills/swift-architecture-skill/SKILL.md`). Conserva las decisiones de Folio y adapta sus ejemplos al target macOS 14.

La documentación oficial y el backlog de Folio están en [Notion](https://app.notion.com/p/Folio-44713d64c8a180b3b5b4c4cc964b219e?source=copy_link).

Toda la actividad en GitHub va en inglés: mensajes de commit, nombres de rama, títulos y cuerpo de PR e issues, y comentarios de revisión. Las notas de Notion, las specs y estas guías siguen en español.

## Entorno de pruebas

El target `Folio` usa SwiftUI y solo compila en macOS. Los paquetes `CashDeposit`, `Transaction` y `Position` no dependen de SwiftUI, así que sus pruebas también corren en Linux.

En macOS:

```bash
swift test --package-path Packages/CashDeposit
swift test --package-path Packages/Transaction
swift test --package-path Packages/Position
swift build   # incluye el ejecutable SwiftUI
```

En Linux (probado con Swift 6.1.2 en Debian 13, sin SwiftUI):

```bash
curl -sL -o /tmp/swift.tar.gz \
  https://download.swift.org/swift-6.1.2-release/debian12/swift-6.1.2-RELEASE/swift-6.1.2-RELEASE-debian12.tar.gz
sudo mkdir -p /opt/swift && sudo tar xzf /tmp/swift.tar.gz -C /opt/swift --strip-components=1
sudo apt-get install -y binutils libc6-dev libcurl4t64 libedit2 libgcc-13-dev \
  libncurses6 libpython3.13 libsqlite3-0 libstdc++-13-dev libxml2 pkg-config tzdata zlib1g-dev
export PATH=/opt/swift/usr/bin:$PATH

swift test --package-path Packages/CashDeposit
swift test --package-path Packages/Transaction
swift test --package-path Packages/Position
```

En Linux, `swift build` en la raíz falla con `no such module 'SwiftUI'`. Es esperado: la app se compila y se prueba en macOS, y el CI (`.github/workflows/ci.yml`) lo hace en un runner `macos-15`.
