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
@Test func savingAnIncomeAddsItToTheDepositsAndToTheCash() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))

    #expect(model.cash?.deposited == Decimal(13_000))
    #expect(model.cash?.available == availableCash(of: model))
    #expect(model.positions.count == 4)
}

@MainActor
@Test func savedIncomesAccumulateInTheDepositsAndInTheCash() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))
    try await model.addDeposit(PortfolioMother.deposit(Decimal(500)))

    #expect(model.cash?.deposited == Decimal(13_500))
    #expect(model.cash?.available == availableCash(of: model))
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

@MainActor
private func availableCash(of model: PortfolioPresentationModel) -> Decimal? {
    guard let cash = model.cash else {
        return nil
    }
    let investedInEUR = model.positions.compactMap(\.investedInEUR).reduce(Decimal.zero, +)
    return cash.deposited - investedInEUR
}
