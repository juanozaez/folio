import Foundation

/// Validates and records a transaction of the requested operation type.
public struct AddTransaction: Sendable {
    private let repository: any TransactionRepository

    public init(repository: any TransactionRepository) {
        self.repository = repository
    }

    public func execute(
        id: TransactionID = TransactionID(rawValue: UUID()),
        type: TransactionOperation,
        ticker: String,
        date: Date,
        quantity: Decimal,
        price: Decimal,
        currencyCode: String
    ) async throws {
        let transaction = try Transaction(
            id: id,
            operation: type,
            ticker: ticker,
            date: date,
            quantity: quantity,
            price: price,
            currencyCode: currencyCode
        )
        try await repository.add(transaction)
    }
}
