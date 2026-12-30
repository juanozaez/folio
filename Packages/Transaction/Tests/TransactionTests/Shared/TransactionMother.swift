import Foundation
import Transaction

/// Builds transactions and reusable transaction scenarios for tests.
public enum TransactionMother {
    public static func aaplSell() throws -> Transaction {
        try make(
            operation: .sell,
            ticker: "AAPL",
            quantity: Decimal(1),
            price: Decimal(150),
            currencyCode: "USD"
        )
    }

    public static func buysAtSamePrice(
        ticker: String,
        quantities: [Decimal],
        price: Decimal,
        currencyCode: String
    ) throws -> [Transaction] {
        try quantities.map { quantity in
            try make(ticker: ticker, quantity: quantity, price: price, currencyCode: currencyCode)
        }
    }

    public static func asmlBuysAtDifferentPrices() throws -> [Transaction] {
        [
            try make(ticker: "ASML", quantity: Decimal(2), price: Decimal(600), currencyCode: "EUR"),
            try make(ticker: "ASML", quantity: Decimal(3), price: Decimal(700), currencyCode: "EUR"),
        ]
    }

    public static func positionSearchScenario() throws -> [Transaction] {
        [
            try make(ticker: "AAPL", quantity: Decimal(2), price: Decimal(100), currencyCode: "USD"),
            try make(ticker: "MSFT", quantity: Decimal(1), price: Decimal(400), currencyCode: "USD"),
            try make(ticker: "AAPL", quantity: Decimal(3), price: Decimal(120), currencyCode: "USD"),
            try make(ticker: "ASML", quantity: Decimal(1), price: Decimal(600), currencyCode: "EUR"),
        ]
    }

    public static func make(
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
