import Foundation

public struct Transaction: Identifiable, Equatable, Sendable {
    public let id: TransactionID
    public let operation: TransactionOperation
    public let ticker: String
    public let date: Date
    public let quantity: Decimal
    public let price: Decimal
    public let currencyCode: String

    public var totalAmount: Decimal {
        quantity * price
    }

    public init(
        id: TransactionID,
        operation: TransactionOperation,
        ticker: String,
        date: Date,
        quantity: Decimal,
        price: Decimal,
        currencyCode: String
    ) throws {
        let normalizedTicker = ticker.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTicker.isEmpty else {
            throw TransactionError.tickerMustNotBeEmpty
        }
        guard quantity > .zero else {
            throw TransactionError.quantityMustBePositive
        }
        guard price >= .zero else {
            throw TransactionError.priceMustNotBeNegative
        }
        let normalizedCurrency = currencyCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedCurrency.isEmpty else {
            throw TransactionError.currencyCodeMustNotBeEmpty
        }

        self.id = id
        self.operation = operation
        self.ticker = normalizedTicker
        self.date = date
        self.quantity = quantity
        self.price = price
        self.currencyCode = normalizedCurrency
    }
}

public struct TransactionID: Hashable, Sendable {
    public let rawValue: UUID

    public init(rawValue: UUID) {
        self.rawValue = rawValue
    }
}

public enum TransactionOperation: String, Equatable, Sendable {
    case buy
    case sell
}

public enum TransactionError: Error, Equatable, Sendable {
    case tickerMustNotBeEmpty
    case quantityMustBePositive
    case priceMustNotBeNegative
    case currencyCodeMustNotBeEmpty
}
