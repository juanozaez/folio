import Foundation

/// In-memory adapter that returns sample transactions and records new ones.
public actor InMemoryTransactionRepository: TransactionRepository {
    private var addedTransactions: [Transaction] = []

    public init() {}

    public func loadTransactions() async throws -> [Transaction] {
        try Self.sampleTransactions() + addedTransactions
    }

    public func add(_ transaction: Transaction) async throws {
        addedTransactions.append(transaction)
    }

    private static func sampleTransactions() throws -> [Transaction] {
        try [
            makeTransaction("00000000-0000-0000-0000-000000000101", ticker: "AAPL", quantity: 12, price: "185.00", currency: "USD"),
            makeTransaction("00000000-0000-0000-0000-000000000102", ticker: "MSFT", quantity: 5, price: "420.00", currency: "USD"),
            makeTransaction("00000000-0000-0000-0000-000000000103", ticker: "NVDA", quantity: 8, price: "120.00", currency: "USD"),
            makeTransaction("00000000-0000-0000-0000-000000000104", ticker: "ASML", quantity: 3, price: "680.00", currency: "EUR"),
        ]
    }
}

private func makeTransaction(
    _ id: String,
    ticker: String,
    quantity: Int,
    price: String,
    currency: String
) throws -> Transaction {
    guard let uuid = UUID(uuidString: id),
          let amount = Decimal(string: price, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid value in the fixed sample transaction fixture")
    }
    return try Transaction(
        id: TransactionID(rawValue: uuid),
        operation: .buy,
        ticker: ticker,
        date: Date(timeIntervalSince1970: 0),
        quantity: Decimal(quantity),
        price: amount,
        currencyCode: currency
    )
}
