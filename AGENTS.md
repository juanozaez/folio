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

The `Folio` executable and the `Portfolio`, `NewCashDeposit` and `NewTransaction` presentation modules use SwiftUI and only build on macOS. The `Transaction`, `Position` and `CashDeposit` aggregate modules and the `StockPrices` and `ExchangeRates` shared modules do not depend on SwiftUI.

On macOS the whole package builds and every test runs:

```bash
swift test
swift build   # includes the presentation modules and the executable
```

On Linux (tested with Swift 6.1.2 on Debian 13, without SwiftUI):

```bash
curl -sL -o /tmp/swift.tar.gz \
  https://download.swift.org/swift-6.1.2-release/debian12/swift-6.1.2-RELEASE/swift-6.1.2-RELEASE-debian12.tar.gz
sudo mkdir -p /opt/swift && sudo tar xzf /tmp/swift.tar.gz -C /opt/swift --strip-components=1
sudo apt-get install -y binutils libc6-dev libcurl4t64 libedit2 libgcc-13-dev \
  libncurses6 libpython3.13 libsqlite3-0 libstdc++-13-dev libxml2 pkg-config tzdata zlib1g-dev
export PATH=/opt/swift/usr/bin:$PATH

swift build --target StockPrices
swift build --target ExchangeRates
swift build --target Transaction
swift build --target Position
swift build --target CashDeposit
```

On Linux, `swift test` and `swift build` at the repository root fail with `no such module 'SwiftUI'`. SwiftPM builds every target in the package, so the SwiftUI modules block the whole build. That is expected: the full suite and the app build on macOS, and CI (`.github/workflows/ci.yml`) does it on a `macos-15` runner. On Linux you can only check that the aggregate modules compile.

A module that does not import SwiftUI can still be verified with its tests: copy it together with its test target into a scratch package outside the repository and run `swift test` there. `StockPrices` and `ExchangeRates` are two of them today. Keep the scratch package out of the repository.

`Portfolio`, `NewCashDeposit` and `NewTransaction` can also go into a scratch package on Linux if you drop their views: `NewCashDepositInput`, `NewTransactionInput` and the Portfolio presentation model only need Foundation, and `PortfolioTotals` has no SwiftUI or Combine at all. Combine is unavailable on Linux, so in the copied `PortfolioPresentationModel.swift` remove `import Combine`, `ObservableObject` and the `@Published` attributes.
