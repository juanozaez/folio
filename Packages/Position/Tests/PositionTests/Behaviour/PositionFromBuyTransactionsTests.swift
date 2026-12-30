import Foundation
import Position
import Testing
import Transaction

@Test func positionFromSingleBuyTransactionUsesItsQuantityPriceAndInvested() throws {
    let buy = try makeBuy(ticker: "AAPL", quantity: Decimal(10), price: decimal("150.00"), currency: "USD")

    let position = try Position.fromBuyTransactions([buy])

    #expect(position.ticker == "AAPL")
    #expect(position.currencyCode == "USD")
    #expect(position.quantity == Decimal(10))
    #expect(position.purchasePrice == decimal("150.00"))
    #expect(position.invested == decimal("1500.00"))
    #expect(position.currentPrice == decimal("150.00"))
}

@Test func positionFromMultipleBuysAtSamePriceSumsQuantityAndInvested() throws {
    let buys = [
        try makeBuy(ticker: "MSFT", quantity: Decimal(4), price: decimal("400.00"), currency: "USD"),
        try makeBuy(ticker: "MSFT", quantity: Decimal(6), price: decimal("400.00"), currency: "USD"),
    ]

    let position = try Position.fromBuyTransactions(buys)

    #expect(position.quantity == Decimal(10))
    #expect(position.purchasePrice == decimal("400.00"))
    #expect(position.invested == decimal("4000.00"))
}

@Test func positionFromMultipleBuysAtDifferentPricesComputesWeightedAverage() throws {
    let buys = [
        try makeBuy(ticker: "ASML", quantity: Decimal(2), price: decimal("600.00"), currency: "EUR"),
        try makeBuy(ticker: "ASML", quantity: Decimal(3), price: decimal("700.00"), currency: "EUR"),
    ]

    let position = try Position.fromBuyTransactions(buys, currentPrice: decimal("720.00"))

    #expect(position.ticker == "ASML")
    #expect(position.currencyCode == "EUR")
    #expect(position.quantity == Decimal(5))
    #expect(position.purchasePrice == decimal("660.00"))
    #expect(position.invested == decimal("3300.00"))
    #expect(position.currentPrice == decimal("720.00"))
    #expect(position.positionValue == decimal("3600.00"))
}

@Test func positionFromEmptyTransactionsThrows() {
    #expect(throws: PositionError.emptyTransactions) {
        try Position.fromBuyTransactions([])
    }
}

@Test func positionFromNonBuyTransactionThrows() throws {
    let sell = try Transaction(
        id: TransactionID(rawValue: UUID()),
        operation: .sell,
        ticker: "AAPL",
        date: Date(timeIntervalSince1970: 0),
        quantity: Decimal(1),
        price: decimal("150.00"),
        currencyCode: "USD"
    )

    #expect(throws: PositionError.nonBuyTransaction) {
        try Position.fromBuyTransactions([sell])
    }
}

@Test func positionFromMismatchedTickersThrows() throws {
    let buys = [
        try makeBuy(ticker: "AAPL", quantity: Decimal(1), price: decimal("150.00"), currency: "USD"),
        try makeBuy(ticker: "MSFT", quantity: Decimal(1), price: decimal("400.00"), currency: "USD"),
    ]

    #expect(throws: PositionError.mismatchedTicker) {
        try Position.fromBuyTransactions(buys)
    }
}

@Test func positionFromMismatchedCurrenciesThrows() throws {
    let buys = [
        try makeBuy(ticker: "ASML", quantity: Decimal(1), price: decimal("600.00"), currency: "EUR"),
        try makeBuy(ticker: "ASML", quantity: Decimal(1), price: decimal("650.00"), currency: "USD"),
    ]

    #expect(throws: PositionError.mismatchedCurrency) {
        try Position.fromBuyTransactions(buys)
    }
}

private func makeBuy(
    ticker: String,
    quantity: Decimal,
    price: Decimal,
    currency: String
) throws -> Transaction {
    try Transaction(
        id: TransactionID(rawValue: UUID()),
        operation: .buy,
        ticker: ticker,
        date: Date(timeIntervalSince1970: 0),
        quantity: quantity,
        price: price,
        currencyCode: currency
    )
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in test fixture: \(value)")
    }
    return amount
}
