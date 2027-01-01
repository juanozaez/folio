import ExchangeRates
import ExchangeRatesTests
import Foundation
import Position
import StockPrices
import StockPricesTests
import Testing
import Transaction
import TransactionTests

@Test func searchPositionsValuesEachPositionAtItsMarketPriceInEUR() async throws {
    let buys = [
        try TransactionMother.make(
            ticker: "AAPL",
            quantity: Decimal(10),
            price: decimal("100.00"),
            currencyCode: "USD"
        )
    ]
    let searchPositions = SearchPositions(
        searchTransactions: SearchTransactions(repository: FakeTransactionRepository(transactions: buys)),
        stockPrices: FakeStockPriceProvider(
            prices: ["AAPL": try StockPrice(price: decimal("150.00"), currencyCode: "USD")]
        ),
        exchangeRates: FakeExchangeRateProvider(rates: [(base: "USD", quote: "EUR", rate: decimal("0.5"))])
    )

    let positions = try await searchPositions.execute()

    #expect(positions.first?.currentPrice == decimal("150.00"))
    #expect(positions.first?.currentPriceInEUR == decimal("75.00"))
    #expect(positions.first?.investedInEUR == decimal("500.00"))
    #expect(positions.first?.positionValueInEUR == decimal("750.00"))
}

@Test func searchPositionsKeepsThePurchasePriceWhenTheMarketPriceIsUnavailable() async throws {
    let buys = [
        try TransactionMother.make(
            ticker: "AAPL",
            quantity: Decimal(10),
            price: decimal("100.00"),
            currencyCode: "USD"
        )
    ]
    let searchPositions = SearchPositions(
        searchTransactions: SearchTransactions(repository: FakeTransactionRepository(transactions: buys)),
        stockPrices: FakeStockPriceProvider(),
        exchangeRates: FakeExchangeRateProvider(rates: [(base: "USD", quote: "EUR", rate: decimal("0.5"))])
    )

    let positions = try await searchPositions.execute()

    #expect(positions.count == 1)
    #expect(positions.first?.currentPrice == decimal("100.00"))
    #expect(positions.first?.investedInEUR == decimal("500.00"))
    #expect(positions.first?.positionValueInEUR == decimal("500.00"))
}

@Test func searchPositionsKeepsThePositionWhenTheExchangeRateIsUnavailable() async throws {
    let buys = [
        try TransactionMother.make(
            ticker: "AAPL",
            quantity: Decimal(10),
            price: decimal("100.00"),
            currencyCode: "USD"
        )
    ]
    let searchPositions = SearchPositions(
        searchTransactions: SearchTransactions(repository: FakeTransactionRepository(transactions: buys)),
        stockPrices: FakeStockPriceProvider(
            prices: ["AAPL": try StockPrice(price: decimal("150.00"), currencyCode: "USD")]
        ),
        exchangeRates: FakeExchangeRateProvider()
    )

    let positions = try await searchPositions.execute()

    #expect(positions.count == 1)
    #expect(positions.first?.currentPrice == decimal("150.00"))
    #expect(positions.first?.investedInEUR == nil)
    #expect(positions.first?.positionValueInEUR == nil)
}

@Test func searchPositionsValuesPositionsInEURWithoutAnExchangeRate() async throws {
    let buys = try TransactionMother.asmlBuysAtDifferentPrices()
    let searchPositions = SearchPositions(
        searchTransactions: SearchTransactions(repository: FakeTransactionRepository(transactions: buys)),
        stockPrices: FakeStockPriceProvider(
            prices: ["ASML": try StockPrice(price: decimal("640.00"), currencyCode: "EUR")]
        ),
        exchangeRates: FakeExchangeRateProvider()
    )

    let positions = try await searchPositions.execute()

    #expect(positions.first?.currentPrice == decimal("640.00"))
    #expect(positions.first?.currentPriceInEUR == decimal("640.00"))
    #expect(positions.first?.investedInEUR == decimal("3300.00"))
    #expect(positions.first?.positionValueInEUR == decimal("3200.00"))
}

@Test func searchPositionsIgnoresAMarketPriceInAnotherCurrency() async throws {
    let buys = [
        try TransactionMother.make(
            ticker: "ASML",
            quantity: Decimal(3),
            price: decimal("680.00"),
            currencyCode: "USD"
        )
    ]
    let searchPositions = SearchPositions(
        searchTransactions: SearchTransactions(repository: FakeTransactionRepository(transactions: buys)),
        stockPrices: FakeStockPriceProvider(
            prices: ["ASML": try StockPrice(price: decimal("640.00"), currencyCode: "EUR")]
        ),
        exchangeRates: FakeExchangeRateProvider(rates: [(base: "USD", quote: "EUR", rate: decimal("0.5"))])
    )

    let positions = try await searchPositions.execute()

    #expect(positions.first?.currentPrice == decimal("680.00"))
    #expect(positions.first?.investedInEUR == decimal("1020.00"))
    #expect(positions.first?.positionValueInEUR == decimal("1020.00"))
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in test fixture: \(value)")
    }
    return amount
}
