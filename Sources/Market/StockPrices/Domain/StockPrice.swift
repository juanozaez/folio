import Foundation

public struct StockPrice: Equatable, Sendable {
    public let price: Decimal
    public let currencyCode: String

    public init(price: Decimal, currencyCode: String) throws {
        guard price > .zero else {
            throw StockPriceError.priceMustBePositive
        }
        let normalizedCurrency = currencyCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedCurrency.isEmpty else {
            throw StockPriceError.currencyCodeMustNotBeEmpty
        }

        self.price = price
        self.currencyCode = normalizedCurrency
    }
}

public enum StockPriceError: Error, Equatable, Sendable {
    case priceMustBePositive
    case currencyCodeMustNotBeEmpty
    case priceNotAvailable(ticker: String)
    case providerUnavailable(ticker: String)
}
