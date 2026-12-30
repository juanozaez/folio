import Foundation
import Position
import Testing
import Transaction

@Test func positionFromSingleBuyTransactionUsesItsQuantityPriceAndInvested() throws {
    let buy = try makeTransaction(ticker: "AAPL", quantity: Decimal(10), price: decimal("150.00"), currency: "USD")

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
        try makeTransaction(ticker: "MSFT", quantity: Decimal(4), price: decimal("400.00"), currency: "USD"),
        try makeTransaction(ticker: "MSFT", quantity: Decimal(6), price: decimal("400.00"), currency: "USD"),
    ]

    let position = try Position.fromBuyTransactions(buys)

    #expect(position.quantity == Decimal(10))
    #expect(position.purchasePrice == decimal("400.00"))
    #expect(position.invested == decimal("4000.00"))
}

@Test func positionFromMultipleBuysAtDifferentPricesComputesWeightedAverage() throws {
    let buys = [
        try makeTransaction(ticker: "ASML", quantity: Decimal(2), price: decimal("600.00"), currency: "EUR"),
        try makeTransaction(ticker: "ASML", quantity: Decimal(3), price: decimal("700.00"), currency: "EUR"),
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
        try makeTransaction(ticker: "AAPL", quantity: Decimal(1), price: decimal("150.00"), currency: "USD"),
        try makeTransaction(ticker: "MSFT", quantity: Decimal(1), price: decimal("400.00"), currency: "USD"),
    ]

    #expect(throws: PositionError.mismatchedTicker) {
        try Position.fromBuyTransactions(buys)
    }
}

@Test func positionFromMismatchedCurrenciesThrows() throws {
    let buys = [
        try makeTransaction(ticker: "ASML", quantity: Decimal(1), price: decimal("600.00"), currency: "EUR"),
        try makeTransaction(ticker: "ASML", quantity: Decimal(1), price: decimal("650.00"), currency: "USD"),
    ]

    #expect(throws: PositionError.mismatchedCurrency) {
        try Position.fromBuyTransactions(buys)
    }
}

@Test func searchPositionsBuildsPositionsFromTransactionsInFirstSeenOrder() async throws {
    let transactions = [
        try makeTransaction(ticker: "AAPL", quantity: Decimal(2), price: decimal("100.00"), currency: "USD"),
        try makeTransaction(ticker: "MSFT", quantity: Decimal(1), price: decimal("400.00"), currency: "USD"),
        try makeTransaction(ticker: "AAPL", quantity: Decimal(3), price: decimal("120.00"), currency: "USD"),
        try makeTransaction(ticker: "ASML", quantity: Decimal(1), price: decimal("600.00"), currency: "EUR"),
    ]
    let searchTransactions = SearchTransactions(repository: StubTransactionRepository(transactions: transactions))

    let positions = try await SearchPositions(searchTransactions: searchTransactions).execute()

    #expect(positions.map(\.ticker) == ["AAPL", "MSFT", "ASML"])
    #expect(positions[0].quantity == Decimal(5))
    #expect(positions[0].purchasePrice == decimal("112.00"))
    #expect(positions[0].invested == decimal("560.00"))
    #expect(positions[0].currencyCode == "USD")
}

@Test func searchPositionsIgnoresSalesAndReturnsNoPositionsWithoutBuys() async throws {
    let sell = try Transaction(
        id: TransactionID(rawValue: UUID()),
        operation: .sell,
        ticker: "AAPL",
        date: Date(timeIntervalSince1970: 0),
        quantity: Decimal(1),
        price: decimal("150.00"),
        currencyCode: "USD"
    )
    let searchTransactions = SearchTransactions(repository: StubTransactionRepository(transactions: [sell]))

    let positions = try await SearchPositions(searchTransactions: searchTransactions).execute()

    #expect(positions.isEmpty)
}

@Test func inMemoryTransactionsBuildTheSamplePortfolioInStableOrder() async throws {
    let searchTransactions = SearchTransactions(repository: InMemoryTransactionRepository())

    let positions = try await SearchPositions(searchTransactions: searchTransactions).execute()

    #expect(positions.map(\.ticker) == ["AAPL", "MSFT", "NVDA", "ASML"])
    #expect(positions.map(\.quantity) == [Decimal(12), Decimal(5), Decimal(8), Decimal(3)])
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

struct StubTransactionRepository: TransactionRepository {
    let transactions: [Transaction]

    func loadTransactions() async throws -> [Transaction] {
        transactions
    }
}

private func makeTransaction(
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

private func positionID(_ value: String) -> PositionID {
    guard let id = UUID(uuidString: value) else {
        preconditionFailure("Invalid UUID in test fixture: \(value)")
    }
    return PositionID(rawValue: id)
}
