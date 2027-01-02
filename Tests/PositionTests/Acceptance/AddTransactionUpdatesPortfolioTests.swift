import ExchangeRates
import Foundation
import Position
import Stock
import Testing
import Transaction

@Test func addedBuyUpdatesAnExistingPositionImmediately() async throws {
    let repository = InMemoryTransactionRepository()
    let addTransaction = AddTransaction(repository: repository)
    let searchPositions = makeSearchPositions(repository: repository)

    try await addTransaction.execute(
        type: .buy,
        ticker: "AAPL",
        date: Date(timeIntervalSince1970: 1_767_225_600),
        quantity: Decimal(8),
        price: Decimal(200),
        currencyCode: "USD"
    )

    let positions = try await searchPositions.execute()

    #expect(positions.map(\.ticker) == ["AAPL", "MSFT", "NVDA", "ASML"])
    #expect(positions.first?.quantity == Decimal(20))
    #expect(positions.first?.invested == Decimal(3820))
    #expect(positions.first?.purchasePrice == Decimal(191))
}

@Test func addedBuyForANewTickerAppearsInThePortfolio() async throws {
    let repository = InMemoryTransactionRepository()
    let addTransaction = AddTransaction(repository: repository)
    let searchPositions = makeSearchPositions(repository: repository)

    try await addTransaction.execute(
        type: .buy,
        ticker: "RYCEY",
        date: Date(timeIntervalSince1970: 1_767_225_600),
        quantity: Decimal(10),
        price: Decimal(5),
        currencyCode: "GBP"
    )

    let positions = try await searchPositions.execute()

    #expect(positions.last?.ticker == "RYCEY")
    #expect(positions.last?.currencyCode == "GBP")
    #expect(positions.last?.invested == Decimal(50))
    #expect(positions.count == 5)
}

@Test func addedSellIsStoredWithoutChangingPositions() async throws {
    let repository = InMemoryTransactionRepository()
    let addTransaction = AddTransaction(repository: repository)
    let searchTransactions = SearchTransactions(repository: repository)
    let searchPositions = makeSearchPositions(searchTransactions: searchTransactions)

    try await addTransaction.execute(
        type: .sell,
        ticker: "AAPL",
        date: Date(timeIntervalSince1970: 1_767_225_600),
        quantity: Decimal(4),
        price: Decimal(210),
        currencyCode: "USD"
    )

    let positions = try await searchPositions.execute()
    let transactions = try await searchTransactions.execute()

    #expect(positions.map(\.quantity) == [Decimal(12), Decimal(5), Decimal(8), Decimal(3)])
    #expect(transactions.filter { $0.operation == .sell }.count == 1)
}

private func makeSearchPositions(repository: InMemoryTransactionRepository) -> SearchPositions {
    makeSearchPositions(searchTransactions: SearchTransactions(repository: repository))
}

private func makeSearchPositions(searchTransactions: SearchTransactions) -> SearchPositions {
    SearchPositions(
        searchTransactions: searchTransactions,
        stocks: CompositeStockProvider(prices: InMemoryStockPriceProvider()),
        exchangeRates: InMemoryExchangeRateProvider()
    )
}
