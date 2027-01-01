import ExchangeRates
import Foundation
import Transaction

public struct Position: Identifiable, Sendable {
    public let id: PositionID
    public let ticker: String
    public let quantity: Decimal
    public let purchasePrice: Decimal
    public let invested: Decimal
    public let currentPrice: Decimal
    public let currencyCode: String
    public let exchangeRateToEUR: ExchangeRate?

    public var positionValue: Decimal {
        quantity * currentPrice
    }

    public var currentPriceInEUR: Decimal? {
        amountInEUR(currentPrice)
    }

    public var investedInEUR: Decimal? {
        amountInEUR(invested)
    }

    public var positionValueInEUR: Decimal? {
        amountInEUR(positionValue)
    }

    public static func fromBuyTransactions(
        _ transactions: [Transaction],
        id: PositionID = PositionID(rawValue: UUID()),
        currentPrice: Decimal? = nil,
        exchangeRateToEUR: ExchangeRate? = nil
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
            currencyCode: first.currencyCode,
            exchangeRateToEUR: exchangeRateToEUR
        )
    }

    public init(
        id: PositionID,
        ticker: String,
        quantity: Decimal,
        purchasePrice: Decimal,
        currentPrice: Decimal,
        currencyCode: String,
        exchangeRateToEUR: ExchangeRate? = nil
    ) throws {
        try self.init(
            id: id,
            ticker: ticker,
            quantity: quantity,
            purchasePrice: purchasePrice,
            invested: quantity * purchasePrice,
            currentPrice: currentPrice,
            currencyCode: currencyCode,
            exchangeRateToEUR: exchangeRateToEUR
        )
    }

    private init(
        id: PositionID,
        ticker: String,
        quantity: Decimal,
        purchasePrice: Decimal,
        invested: Decimal,
        currentPrice: Decimal,
        currencyCode: String,
        exchangeRateToEUR: ExchangeRate?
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
        let normalizedCurrency = CurrencyCode.normalized(currencyCode)
        guard !normalizedCurrency.isEmpty else {
            throw PositionError.currencyCodeMustNotBeEmpty
        }
        if let exchangeRateToEUR {
            guard
                exchangeRateToEUR.base == normalizedCurrency,
                exchangeRateToEUR.quote == CurrencyCode.eur
            else {
                throw PositionError.exchangeRateCurrencyMismatch
            }
        }

        self.id = id
        self.ticker = ticker
        self.quantity = quantity
        self.purchasePrice = purchasePrice
        self.invested = invested
        self.currentPrice = currentPrice
        self.currencyCode = normalizedCurrency
        self.exchangeRateToEUR = exchangeRateToEUR
    }

    private func amountInEUR(_ amount: Decimal) -> Decimal? {
        guard currencyCode != CurrencyCode.eur else {
            return amount
        }
        return exchangeRateToEUR?.convert(amount)
    }
}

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
    case currencyCodeMustNotBeEmpty
    case exchangeRateCurrencyMismatch
    case emptyTransactions
    case nonBuyTransaction
    case mismatchedTicker
    case mismatchedCurrency
}
