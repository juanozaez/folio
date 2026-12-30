import Foundation
import Transaction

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
    case emptyTransactions
    case nonBuyTransaction
    case mismatchedTicker
    case mismatchedCurrency
}

/// A holding entity with one currency shared by its purchase and current prices.
public struct Position: Identifiable, Sendable {
    public let id: PositionID
    public let ticker: String
    public let quantity: Decimal
    public let purchasePrice: Decimal
    public let invested: Decimal
    public let currentPrice: Decimal
    public let currencyCode: String

    /// Value of the holding at its current price, before any presentation rounding.
    public var positionValue: Decimal {
        quantity * currentPrice
    }

    /// Builds a position from buys for one ticker and currency.
    public static func fromBuyTransactions(
        _ transactions: [Transaction],
        id: PositionID = PositionID(rawValue: UUID()),
        currentPrice: Decimal? = nil
    ) throws -> Position {
        guard let first = transactions.first else {
            throw PositionError.emptyTransactions
        }

        var totalQuantity = Decimal.zero
        var totalInvested = Decimal.zero
        for transaction in transactions {
            guard transaction.operation == .buy else {
                throw PositionError.nonBuyTransaction
            }
            guard transaction.ticker == first.ticker else {
                throw PositionError.mismatchedTicker
            }
            guard transaction.currencyCode == first.currencyCode else {
                throw PositionError.mismatchedCurrency
            }
            totalQuantity += transaction.quantity
            totalInvested += transaction.totalAmount
        }

        let weightedAveragePrice = totalInvested / totalQuantity
        return try Position(
            id: id,
            ticker: first.ticker,
            quantity: totalQuantity,
            purchasePrice: weightedAveragePrice,
            invested: totalInvested,
            currentPrice: currentPrice ?? weightedAveragePrice,
            currencyCode: first.currencyCode
        )
    }

    public init(
        id: PositionID,
        ticker: String,
        quantity: Decimal,
        purchasePrice: Decimal,
        currentPrice: Decimal,
        currencyCode: String
    ) throws {
        try self.init(
            id: id,
            ticker: ticker,
            quantity: quantity,
            purchasePrice: purchasePrice,
            invested: quantity * purchasePrice,
            currentPrice: currentPrice,
            currencyCode: currencyCode
        )
    }

    private init(
        id: PositionID,
        ticker: String,
        quantity: Decimal,
        purchasePrice: Decimal,
        invested: Decimal,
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
        self.invested = invested
        self.currentPrice = currentPrice
        self.currencyCode = currencyCode
    }
}
