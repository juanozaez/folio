# Folio

Follow the engineering guides in `.agents/guidelines/`:

- `architecture.md`: modules and dependencies.
- `testing.md`: testing strategy.
- `swiftui.md`: interface and state.
- `workflow.md`: from the Notion card or spec to PR, review and merge.

Business and domain context lives in `.agents/context/`.

Skills live in `.agents/skills/<name>/SKILL.md` (AgentSkills format). They load on their own: the frontmatter `description` decides when they are invoked, and their `references/`, `scripts/` and `assets/` are read only on demand.

For architecture tasks use the `swift-architecture-skill` (`.agents/skills/swift-architecture-skill/SKILL.md`). Keep Folio's decisions and adapt its examples to the macOS 14 target.

Official documentation and the Folio backlog are in [Notion](https://app.notion.com/p/Folio-44713d64c8a180b3b5b4c4cc964b219e?source=copy_link).

All GitHub activity is written in English: commit messages, branch names, PR and issue titles and bodies, and review comments. Documentation under `.agents/` is also in English. Notion notes and specs stay in Spanish.

Open every PR ready for review, never as a draft.

## Test environment

The `Folio` target uses SwiftUI and only builds on macOS. The `CashDeposit`, `Transaction` and `Position` packages do not depend on SwiftUI, so their tests also run on Linux.

On macOS:

```bash
swift test --package-path Packages/CashDeposit
swift test --package-path Packages/Transaction
swift test --package-path Packages/Position
swift build   # includes the SwiftUI executable
```

On Linux (tested with Swift 6.1.2 on Debian 13, without SwiftUI):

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

On Linux, `swift build` at the repository root fails with `no such module 'SwiftUI'`. That is expected: the app builds and is tested on macOS, and CI (`.github/workflows/ci.yml`) does it on a `macos-15` runner.
