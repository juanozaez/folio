import Foundation
@testable import Transaction

enum TransactionMother {
    static func make(
        id: TransactionID = TransactionID(rawValue: UUID()),
        operation: TransactionOperation = .buy,
        ticker: String = "AAPL",
        date: Date = Date(timeIntervalSince1970: 1_767_225_600),
        quantity: Decimal = Decimal(1),
        price: Decimal = Decimal(100),
        currencyCode: String = "USD"
    ) throws -> Transaction {
        try Transaction(
            id: id,
            operation: operation,
            ticker: ticker,
            date: date,
            quantity: quantity,
            price: price,
            currencyCode: currencyCode
        )
    }
}
