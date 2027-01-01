# Testing

## Principles

- Organize tests by behaviour and integration level, not one test class per production type.
- Name each test after the observable result it verifies.
- Check results and effects visible through the port, not private implementation details.
- Use valid test data by default, with constructors and factories that have descriptive names. State the relevant values explicitly and avoid randomness that makes failures hard to reproduce.
- When you add a rule, add the test in the layer that owns that rule; avoid repeating the same test at every level.

## Test doubles

- Name doubles with the `Fake` prefix and the port they implement (`FakeTransactionRepository`, `FakeCashDepositRepository`); do not use `Stub`, `Mock` or `Dummy`.
- Use the `Recording` prefix when the double records interactions or errors so the test can assert on them (`RecordingCashDepositRepository`).
- Place the double next to the module that owns the port.
- Every module keeps its shared fixtures in `Tests/<Module>Tests/Shared/`: the fakes for its ports and its Object Mothers. They are `public`, so another test target reuses them by importing `<Module>Tests` instead of duplicating them. For example, `CashDepositTests` imports `TransactionTests` to reach `TransactionMother`.
- Reserve the `Mother` suffix for test-data factories (`TransactionMother`, `PositionMother`).

## Domain and application tests

- Keep each module's tests in `Tests/<Module>Tests/` with Swift Testing, organized in these folders:
  - `Behaviour/`: domain invariant and use case tests (for example, `SearchPositionTests`).
  - `Integration/`: adapter and infrastructure tests.
  - `Acceptance/`: full-flow tests.
  - `Shared/`: fakes and Object Mothers, `public` so other test targets can import them.
- Test invariants directly on domain types and use case results through their ports.
- Use in-memory fake implementations for ports. Do not start GRDB, network or SwiftUI to verify business rules.
- Cover the happy path and the relevant boundaries and business rules. Check the resulting state and visible effects, for example that an operation was saved.

## Integration tests

- Add integration tests for GRDB adapters: mapping, queries, storage constraints and migrations on a temporary SQLite database.
- Test CSV import and price providers at their boundaries, simulating files or external responses without depending on live services.
- Keep each test focused on the external boundary it verifies.

## UI tests

- Use UI tests for SwiftUI-specific and accessibility behaviours that cannot be verified reliably in the aggregate module or in integration.
- Avoid testing internal visual details when a domain, application or adapter test can verify the needed behaviour.

## Maintenance

- When boundaries or architectural decisions change, update the corresponding documentation.
- The separation between behavioural unit tests, adapter integration and flow tests is inspired by `/Users/juanlu/Dev/OLA/ola-backend-tribe/.ai/guidelines/testing.md`; its frameworks and backend structure are not carried over.
