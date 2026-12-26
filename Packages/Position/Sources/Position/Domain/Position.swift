import Foundation

/// Stable identity for a position, independent of its ticker symbol.
public struct PositionID: Hashable, Sendable {
    public let rawValue: UUID

    public init(rawValue: UUID) {
        self.rawValue = rawValue
    }
}

public enum PositionError: Error, Equatable, Sendable {
    case quantityMustBePositive
    case purchasePriceMustBePositive
    case currentPriceMustBePositive
}

/// A holding entity with one currency shared by its purchase and current prices.
public struct Position: Identifiable, Sendable {
    public let id: PositionID
    public let ticker: String
    public let quantity: Decimal
    public let purchasePrice: Decimal
    public let currentPrice: Decimal
    public let currencyCode: String

    /// Value of the holding at its current price, before any presentation rounding.
    public var positionValue: Decimal {
        quantity * currentPrice
    }

    public init(
        id: PositionID,
        ticker: String,
        quantity: Decimal,
        purchasePrice: Decimal,
        currentPrice: Decimal,
        currencyCode: String
    ) throws {
        guard quantity > .zero else {
            throw PositionError.quantityMustBePositive
        }
        guard purchasePrice > .zero else {
            throw PositionError.purchasePriceMustBePositive
        }
        guard currentPrice > .zero else {
            throw PositionError.currentPriceMustBePositive
        }

        self.id = id
        self.ticker = ticker
        self.quantity = quantity
        self.purchasePrice = purchasePrice
        self.currentPrice = currentPrice
        self.currencyCode = currencyCode
    }
}
