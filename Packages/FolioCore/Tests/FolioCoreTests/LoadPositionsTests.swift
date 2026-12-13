import Foundation
import FolioCore
import FolioSampleData
import Testing

@Test func loadPositionsReturnsThePositionsProvidedByItsPort() async throws {
    let expected = [
        Position(
            ticker: "TEST",
            quantity: decimal("1.25"),
            purchasePrice: decimal("10.00"),
            currentPrice: decimal("11.00"),
            currencyCode: "USD"
        )
    ]
    let useCase = LoadPositions(repository: InMemoryPositionRepository(positions: expected))

    #expect(try await useCase.execute() == expected)
}

@Test func examplePositionsMatchTheApprovedFixtureInStableOrder() async throws {
    let useCase = LoadPositions(repository: ExamplePositionRepository())

    #expect(try await useCase.execute() == [
        Position(
            ticker: "AAPL",
            quantity: Decimal(4),
            purchasePrice: decimal("172.35"),
            currentPrice: decimal("181.20"),
            currencyCode: "USD"
        ),
        Position(
            ticker: "MSFT",
            quantity: Decimal(2),
            purchasePrice: decimal("401.10"),
            currentPrice: decimal("417.80"),
            currencyCode: "USD"
        ),
        Position(
            ticker: "NVDA",
            quantity: Decimal(3),
            purchasePrice: decimal("118.50"),
            currentPrice: decimal("126.40"),
            currencyCode: "USD"
        ),
        Position(
            ticker: "SAP",
            quantity: Decimal(5),
            purchasePrice: decimal("168.20"),
            currentPrice: decimal("174.60"),
            currencyCode: "EUR"
        ),
        Position(
            ticker: "VOW3",
            quantity: Decimal(6),
            purchasePrice: decimal("112.40"),
            currentPrice: decimal("109.75"),
            currencyCode: "EUR"
        )
    ])
}

private struct InMemoryPositionRepository: PositionRepository {
    let positions: [Position]

    func loadPositions() async throws -> [Position] {
        positions
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in the fixed test fixture: \(value)")
    }
    return amount
}
