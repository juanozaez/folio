import Foundation

/// A holding row with one currency shared by its purchase and current prices.
public struct Position: Equatable, Sendable {
    public let ticker: String
    public let quantity: Decimal
    public let purchasePrice: Decimal
    public let currentPrice: Decimal
    public let currencyCode: String

    public init(
        ticker: String,
        quantity: Decimal,
        purchasePrice: Decimal,
        currentPrice: Decimal,
        currencyCode: String
    ) {
        self.ticker = ticker
        self.quantity = quantity
        self.purchasePrice = purchasePrice
        self.currentPrice = currentPrice
        self.currencyCode = currencyCode
    }
}
