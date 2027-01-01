import Foundation

public struct MarketPrice: Equatable, Sendable {
    public let price: Decimal
    public let currencyCode: String

    public init(price: Decimal, currencyCode: String) throws {
        guard price > .zero else {
            throw MarketPriceError.priceMustBePositive
        }
        let normalizedCurrency = currencyCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedCurrency.isEmpty else {
            throw MarketPriceError.currencyCodeMustNotBeEmpty
        }

        self.price = price
        self.currencyCode = normalizedCurrency
    }
}

public enum MarketPriceError: Error, Equatable, Sendable {
    case priceMustBePositive
    case currencyCodeMustNotBeEmpty
    case priceNotAvailable(ticker: String)
    case providerUnavailable(ticker: String)
}
