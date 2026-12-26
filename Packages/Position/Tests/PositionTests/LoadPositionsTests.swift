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

@Test func inMemoryPositionsMatchTheSampleFixtureInStableOrder() async throws {
    let useCase = LoadPositions(repository: PositionInfrastructure.InMemoryPositionRepository())
    let expected = try PositionMother.samplePortfolio()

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

@Test func positionValueUsesQuantityTimesCurrentPrice() throws {
    let position = try PositionMother.testPosition()

    #expect(position.positionValue == decimal("13.75"))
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
