import ExchangeRates
import Foundation
import Position
import Stock
import Testing
import Transaction
import TransactionTests

@Test func positionConvertsItsAmountsToEURWithTheExchangeRate() throws {
    let position = try Position(
        id: positionID("00000000-0000-0000-0000-000000000098"),
        stock: Stock(ticker: "AAPL", name: "AAPL"),
        quantity: Decimal(10),
        purchasePrice: decimal("100.00"),
        currentPrice: decimal("12.00"),
        currencyCode: "USD",
        exchangeRateToEUR: try exchangeRate(rate: "0.5")
    )

    #expect(position.currentPriceInEUR == decimal("6.00"))
    #expect(position.investedInEUR == decimal("500.00"))
    #expect(position.positionValueInEUR == decimal("60.00"))
}

@Test func positionInEURNeedsNoExchangeRate() throws {
    let position = try Position(
        id: positionID("00000000-0000-0000-0000-000000000098"),
        stock: Stock(ticker: "ASML", name: "ASML"),
        quantity: Decimal(5),
        purchasePrice: decimal("660.00"),
        currentPrice: decimal("640.00"),
        currencyCode: "EUR"
    )

    #expect(position.currentPriceInEUR == decimal("640.00"))
    #expect(position.investedInEUR == decimal("3300.00"))
    #expect(position.positionValueInEUR == decimal("3200.00"))
}

@Test func positionWithoutExchangeRateHasUnknownEURAmounts() throws {
    let position = try PositionMother.testPosition()

    #expect(position.currentPriceInEUR == nil)
    #expect(position.investedInEUR == nil)
    #expect(position.positionValueInEUR == nil)
}

@Test func positionFromBuysConvertsTheInvestedAmountToEUR() throws {
    let buys = try TransactionMother.buysAtSamePrice(
        ticker: "AAPL",
        quantities: [Decimal(2), Decimal(3)],
        price: decimal("100.00"),
        currencyCode: "USD"
    )

    let position = try Position.fromBuyTransactions(
        buys,
        currentPrice: decimal("120.00"),
        exchangeRateToEUR: exchangeRate(rate: "0.5")
    )

    #expect(position.investedInEUR == decimal("250.00"))
    #expect(position.positionValueInEUR == decimal("300.00"))
}

@Test func positionRejectsAnExchangeRateFromAnotherCurrency() throws {
    let rate = try exchangeRate(base: "GBP", quote: "EUR", rate: "1.2")

    #expect(throws: PositionError.exchangeRateCurrencyMismatch) {
        try Position(
            id: positionID("00000000-0000-0000-0000-000000000098"),
            stock: Stock(ticker: "AAPL", name: "AAPL"),
            quantity: Decimal(1),
            purchasePrice: decimal("100.00"),
            currentPrice: decimal("120.00"),
            currencyCode: "USD",
            exchangeRateToEUR: rate
        )
    }
}

@Test func positionRejectsAnExchangeRateThatDoesNotQuoteEUR() throws {
    let rate = try exchangeRate(base: "USD", quote: "CAD", rate: "1.4")

    #expect(throws: PositionError.exchangeRateCurrencyMismatch) {
        try Position(
            id: positionID("00000000-0000-0000-0000-000000000098"),
            stock: Stock(ticker: "AAPL", name: "AAPL"),
            quantity: Decimal(1),
            purchasePrice: decimal("100.00"),
            currentPrice: decimal("120.00"),
            currencyCode: "USD",
            exchangeRateToEUR: rate
        )
    }
}

@Test func positionRejectsAnEmptyCurrencyCode() {
    #expect(throws: PositionError.currencyCodeMustNotBeEmpty) {
        try Position(
            id: positionID("00000000-0000-0000-0000-000000000098"),
            stock: Stock(ticker: "AAPL", name: "AAPL"),
            quantity: Decimal(1),
            purchasePrice: decimal("100.00"),
            currentPrice: decimal("120.00"),
            currencyCode: "  "
        )
    }
}

@Test func positionNormalizesItsCurrencyCode() throws {
    let position = try Position(
        id: positionID("00000000-0000-0000-0000-000000000098"),
        stock: Stock(ticker: "AAPL", name: "AAPL"),
        quantity: Decimal(1),
        purchasePrice: decimal("100.00"),
        currentPrice: decimal("120.00"),
        currencyCode: " usd "
    )

    #expect(position.currencyCode == "USD")
}

private func exchangeRate(
    base: String = "USD",
    quote: String = "EUR",
    rate: String
) throws -> ExchangeRate {
    try ExchangeRate(
        base: base,
        quote: quote,
        rate: decimal(rate),
        publishedOn: Date(timeIntervalSince1970: 1_798_675_200)
    )
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in test fixture: \(value)")
    }
    return amount
}

private func positionID(_ value: String) -> PositionID {
    guard let id = UUID(uuidString: value) else {
        preconditionFailure("Invalid UUID in test fixture: \(value)")
    }
    return PositionID(rawValue: id)
}
