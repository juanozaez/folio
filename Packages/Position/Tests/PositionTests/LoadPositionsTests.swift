import Foundation
import Position
import PositionInfrastructure
import Testing

@Test func loadPositionsReturnsThePositionsProvidedByItsPort() async throws {
    let expected = [try PositionMother.testPosition()]
    let useCase = LoadPositions(repository: StubPositionRepository(positions: expected))

    let actual = try await useCase.execute()
    #expect(actual.map(snapshot) == expected.map(snapshot))
}

@Test func inMemoryPositionsMatchTheApprovedFixtureInStableOrder() async throws {
    let useCase = LoadPositions(repository: PositionInfrastructure.InMemoryPositionRepository())
    let expected = try PositionMother.approvedPortfolio()

    let positions = try await useCase.execute()
    #expect(positions.map(snapshot) == expected.map(snapshot))
}

@Test func positionRejectsNonPositiveQuantity() {
    for quantity in [Decimal.zero, Decimal(-1)] {
        #expect(throws: PositionError.quantityMustBePositive) {
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000099"),
                ticker: "TEST",
                quantity: quantity,
                purchasePrice: decimal("10.00"),
                currentPrice: decimal("11.00"),
                currencyCode: "USD"
            )
        }
    }
}

@Test func positionRejectsNonPositivePurchasePrice() {
    for purchasePrice in [Decimal.zero, Decimal(-1)] {
        #expect(throws: PositionError.purchasePriceMustBePositive) {
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000099"),
                ticker: "TEST",
                quantity: Decimal(1),
                purchasePrice: purchasePrice,
                currentPrice: decimal("11.00"),
                currencyCode: "USD"
            )
        }
    }
}

@Test func positionRejectsNonPositiveCurrentPrice() {
    for currentPrice in [Decimal.zero, Decimal(-1)] {
        #expect(throws: PositionError.currentPriceMustBePositive) {
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000099"),
                ticker: "TEST",
                quantity: Decimal(1),
                purchasePrice: decimal("10.00"),
                currentPrice: currentPrice,
                currencyCode: "USD"
            )
        }
    }
}

private final class PositionMother {
    private init() {}

    static func testPosition() throws -> Position {
        try Position(
            id: positionID("00000000-0000-0000-0000-000000000099"),
            ticker: "TEST",
            quantity: decimal("1.25"),
            purchasePrice: decimal("10.00"),
            currentPrice: decimal("11.00"),
            currencyCode: "USD"
        )
    }

    static func approvedPortfolio() throws -> [Position] {
        [
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000001"),
                ticker: "AAPL",
                quantity: Decimal(4),
                purchasePrice: decimal("172.35"),
                currentPrice: decimal("181.20"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000002"),
                ticker: "MSFT",
                quantity: Decimal(2),
                purchasePrice: decimal("401.10"),
                currentPrice: decimal("417.80"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000003"),
                ticker: "NVDA",
                quantity: Decimal(3),
                purchasePrice: decimal("118.50"),
                currentPrice: decimal("126.40"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000004"),
                ticker: "SAP",
                quantity: Decimal(5),
                purchasePrice: decimal("168.20"),
                currentPrice: decimal("174.60"),
                currencyCode: "EUR"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000005"),
                ticker: "VOW3",
                quantity: Decimal(6),
                purchasePrice: decimal("112.40"),
                currentPrice: decimal("109.75"),
                currencyCode: "EUR"
            )
        ]
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in the fixed test fixture: \(value)")
    }
    return amount
}

private func positionID(_ value: String) -> PositionID {
    guard let id = UUID(uuidString: value) else {
        preconditionFailure("Invalid UUID in the fixed test fixture: \(value)")
    }
    return PositionID(rawValue: id)
}

private struct PositionSnapshot: Equatable {
    let id: PositionID
    let ticker: String
    let quantity: Decimal
    let purchasePrice: Decimal
    let currentPrice: Decimal
    let currencyCode: String

    init(_ position: Position) {
        id = position.id
        ticker = position.ticker
        quantity = position.quantity
        purchasePrice = position.purchasePrice
        currentPrice = position.currentPrice
        currencyCode = position.currencyCode
    }
}

private func snapshot(_ position: Position) -> PositionSnapshot {
    PositionSnapshot(position)
}
