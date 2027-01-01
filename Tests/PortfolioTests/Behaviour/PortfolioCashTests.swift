import CashDeposit
import ExchangeRates
import Foundation
import NewCashDeposit
@testable import Portfolio
import Position
import StockPrices
import Testing
import Transaction

@MainActor
@Test func cashIsUnknownUntilThePortfolioLoads() {
    let model = makeModel()

    #expect(model.cash == nil)
}

@MainActor
@Test func savingAnIncomeUpdatesTheCashBalanceAndThePositions() async throws {
    let model = makeModel()

    try await model.addDeposit(income(Decimal(3_000)))

    #expect(model.cash == Cash(available: Decimal(960)))
    #expect(model.positions.count == 4)
}

@MainActor
@Test func savedIncomesAccumulateInTheCashBalance() async throws {
    let model = makeModel()

    try await model.addDeposit(income(Decimal(3_000)))
    try await model.addDeposit(income(Decimal(500)))

    #expect(model.cash == Cash(available: Decimal(1_460)))
}

@MainActor
@Test func positionsArriveWithTheirMarketPriceAndTheirEURValue() async throws {
    let model = makeModel()

    try await model.addDeposit(income(Decimal(3_000)))

    let position = try #require(model.positions.first)
    #expect(position.ticker == "AAPL")
    #expect(position.currentPrice == Decimal(232.5))
    #expect(position.currentPriceInEUR != nil)
    #expect(position.investedInEUR != nil)
    #expect(position.positionValueInEUR != nil)
}

@MainActor
private func makeModel() -> PortfolioPresentationModel {
    let depositRepository = InMemoryCashDepositRepository()
    let transactionRepository = InMemoryTransactionRepository()
    let searchTransactions = SearchTransactions(repository: transactionRepository)

    return PortfolioPresentationModel(
        loadPositions: SearchPositions(
            searchTransactions: searchTransactions,
            stockPrices: InMemoryStockPriceProvider(),
            exchangeRates: InMemoryExchangeRateProvider()
        ),
        addTransaction: AddTransaction(repository: transactionRepository),
        calculateCash: CalculateCash(
            depositRepository: depositRepository,
            searchTransactions: searchTransactions
        ),
        addCashDeposit: AddCashDeposit(repository: depositRepository)
    )
}

private func income(_ amount: Decimal) -> NewCashDepositInput {
    NewCashDepositInput(date: Date(timeIntervalSince1970: 1_767_225_600), amount: amount)
}
