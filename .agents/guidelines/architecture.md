# Architecture

## Code comments

- Do not add comments to production code or tests, including documentation comments. Express intent through names and structure.

## DDD

- Keep Folio as a modular monolith: one Swift package whose targets are its modules. There are three kinds of module.
  - Aggregate modules hold the domain, the use cases, their ports and the in-memory adapters: `Sources/<Aggregate>/` (for example, `Sources/Position/`).
  - Shared domain modules hold a business concept that several aggregates and screens consume and that no single aggregate owns: `Sources/Market/Stock/` holds the stock of a market (its ticker, its name, its logo and its price), the ports that supply them and the composite that joins the price of a provider with the identity it knows in memory, and `Sources/Market/ExchangeRates/` holds the exchange rate of a currency pair and its port. A shared module never depends on another shared module or on an aggregate; an aggregate or the app may depend on them.
  - Presentation modules hold screens that consume use cases from one or more aggregates: `Sources/<Screen>/` (for example, `Sources/Portfolio/`).
- A presentation module may depend on several aggregates; that is its job, not a smell. An aggregate module never imports a presentation module.
- Declare each module's dependencies in `Package.swift`. SwiftPM rejects an `import` of a target that is not declared, so the boundary is enforced by the compiler rather than by convention.
- Inside each module, organize the code by the `Domain/`, `Application/` and `Infrastructure/` layers. Place ports and repositories in `Domain/` (there is no `Application/Ports/` folder) and group use cases under `Application/<Action>/` (for example, `Application/Search/SearchPositions.swift`). Do not turn every internal folder into another target.
- Model business concepts with Folio's own names. Entities and value types protect their invariants and expose meaningful operations; avoid domain models that are only data with rules scattered across use cases.
- Place each rule next to the concept that can guarantee it: in a value type when it validates an isolated value, in an entity or aggregate when it depends on its state, and in the use case when it coordinates data or policies from several objects.
- Validate the shape and syntax of external data at the entry point. The rules that decide whether an operation is valid for the business belong in the aggregate module and must not be duplicated in the interface or in the persistence adapter.
- Use value types when they add meaning, validation or type safety (for example, currency or identifiers). Do not automatically wrap every `String`, number or date; the abstraction must protect a rule or clarify a concept.
- Prefer immutable values and explicit transitions that produce an updated state. Centralize the creation of valid states with initializers or factories appropriate to the Swift types.
- Keep domain errors independent of SwiftUI, GRDB and providers. Translate domain errors into the right state or message at the presentation boundary.

## Layers

### Domain

- `Sources/<Aggregate>/` contains the domain, the use cases, their ports and the aggregate's in-memory adapters; it must not depend on SwiftUI, AppKit, GRDB or external providers. Shared modules (`Sources/Market/Stock/`, `Sources/Market/ExchangeRates/`) follow the same `Domain/`, `Application/` and `Infrastructure/` layout, and the same rule applies to their `Domain/` and `Application/`: only the adapter layer talks to an external provider.
- Organize each aggregate module into `Domain/`, `Application/` and `Infrastructure/` inside `Sources/<Aggregate>/`. The ports and repositories the application consumes live in `Domain/`.
- Protect financial invariants in the domain; do not compute amounts, quantities, dividends or returns in views or adapters.

### Application

- Each use case represents a user intention or a system operation and coordinates the domain with the ports it needs.
- Keep screen formatting and SQL, HTTP or CSV details out of the use cases.
- Keep transactions at the application or persistence boundary that can guarantee atomicity. An operation with several persistent changes must not leave a partial state.

### Infrastructure

- `Sources/Folio/Infrastructure/` contains the adapters the app owns: GRDB/SQLite and CSV import.
- Each market module keeps its own adapters: `Sources/Market/Stock/Infrastructure/` holds the price client and the stock catalog and `Sources/Market/ExchangeRates/Infrastructure/` the exchange rate client and, later, the rate cache. A shared module keeps its adapters in its own `Infrastructure/`; its `Domain/` and `Application/` never import them.
- Adapters implement the aggregate modules' ports and translate between Folio's language and storage formats or external providers.
- If an external provider has concepts incompatible with Folio, translate them in the adapter and do not propagate them into the domain.
- GRDB is a detail of the persistence adapter; that adapter owns versioned, incremental migrations.

### Presentation

- `Sources/<Screen>/` contains the SwiftUI presentation: the views and their presentation models.
- `Sources/Folio/` contains the composition root and the app-level adapters.
- Swift Charts belongs to presentation. Use AppKit from the app only when SwiftUI does not cover a native capability you need.
- The app must be able to view the portfolio and record transactions offline.

## Ports and adapters

- Keep ports oriented to the capability each use case consumes. Avoid large interfaces shaped like a universal service.
- Do not leak GRDB, SwiftUI, AppKit or external provider names or types through the aggregate modules.
- Isolate storage, network, import, provider and price cache behind small ports.
- Dependencies point from the app and its adapters towards the aggregate module; domain and application do not know external details.

## Clean Architecture

- Apply the dependency rule towards the domain: presentation and infrastructure may depend on an aggregate module; that module never imports or knows the app, GRDB, SwiftUI or external services.
- Start each capability with the minimum it needs: an intention and its use case, its ports, an adapter when there is a concrete integration, and a presentation entry point. Do not add protocols or layers without a reason to change or a test.
- Keep each use case focused on one business operation. If it accumulates independent flows, split them by intention and compose them from the application level.
- Define persistence and read contracts in `Domain/` and their implementations in `Infrastructure/`. Contracts take and return domain types, not GRDB rows, network DTOs or CSV models.
- Convert rows, provider responses and CSV records into Folio types in the corresponding adapter. Keep those conversions deterministic and test invalid inputs and boundaries.
- Inject ports into use cases and presentation state. Building concrete implementations belongs to the composition root.
- Presentation expresses user intention, invokes use cases and turns their results into view state. It does not import or call concrete repositories directly.
- Propagate cancellation through asynchronous tasks. Cancel work tied to a view when it is no longer relevant, and check for cancellation before long computations when needed.
- If a screen or capability is small, keep a direct, simple path within these boundaries; do not introduce ceremonial layers until logic, variation or tests justify them.

## Anti-corruption layers

- Treat every external integration as a boundary: convert its models, errors and conventions into Folio's language inside its adapter.
- Do not expose provider types in aggregate module contracts, and do not let a provider decision become a domain rule by accident.
- For imported data, separate format and structure errors from business errors, and keep enough context to report which row or value could not be processed.

## Composition root and injection

- The app is the only composition root: it builds concrete implementations and injects them into use cases and presentation.
- Prefer explicit dependencies over global singletons or hidden service lookups.
- Keep types focused, use `internal` access by default, and expose from each module only the contracts the app needs.

## Swift and concurrency

- Respect Swift 6 and macOS 14. Check availability for later APIs.
- Prefer `async`/`await` and explicit actor isolation for shared mutable state. Interface state belongs to the main actor; do not block the main thread with I/O or expensive computation.
- Cross concurrency boundaries with `Sendable` values. Justify and document any `@unchecked Sendable`.

## Folio decisions

- Local SQLite is the primary data source; the app must work offline to view the portfolio and record transactions.
- CSV is an exchange format, not a complete backup of the database.
- Do not add external dependencies to aggregate modules, and do not settle product or finance decisions with technical assumptions.
- Check the project note `Folio/Arquitectura y Stack` in Notion for current product decisions and boundaries.

## References

- Clean Architecture principles adapted from [swift-architecture-skill: clean-architecture.md](https://github.com/efremidze/swift-architecture-skill/blob/main/swift-architecture-skill/references/clean-architecture.md). They were adjusted to Folio's boundaries and names; the document was not copied verbatim.
- DDD and hexagonal practices adapted from `/Users/juanlu/Dev/OLA/ola-backend-tribe/.ai/guidelines/architecture.md`; Kotlin, Spring, HTTP and backend-structure conventions are excluded.
