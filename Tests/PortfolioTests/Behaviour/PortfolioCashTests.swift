import CashDeposit
import Foundation
@testable import Portfolio
import Testing

@MainActor
@Test func cashIsUnknownUntilThePortfolioLoads() {
    let model = PortfolioMother.model()

    #expect(model.cash == nil)
}

@MainActor
@Test func savingAnIncomeUpdatesTheCashBalanceAndThePositions() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))

    #expect(model.cash == Cash(available: Decimal(10_960)))
    #expect(model.positions.count == 4)
}

@MainActor
@Test func savedIncomesAccumulateInTheCashBalance() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))
    try await model.addDeposit(PortfolioMother.deposit(Decimal(500)))

    #expect(model.cash == Cash(available: Decimal(11_460)))
}

@MainActor
@Test func positionsArriveWithTheirMarketPriceAndTheirEURValue() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))

    let position = try #require(model.positions.first)
    #expect(position.ticker == "AAPL")
    #expect(position.currentPrice == Decimal(232.5))
    #expect(position.currentPriceInEUR != nil)
    #expect(position.investedInEUR != nil)
    #expect(position.positionValueInEUR != nil)
}
