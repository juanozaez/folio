import Foundation

public struct ExchangeRate: Equatable, Sendable {
    public let base: String
    public let quote: String
    public let rate: Decimal
    public let publishedOn: Date

    public init(base: String, quote: String, rate: Decimal, publishedOn: Date) throws {
        let normalizedBase = CurrencyCodes.normalized(base)
        let normalizedQuote = CurrencyCodes.normalized(quote)
        guard !normalizedBase.isEmpty, !normalizedQuote.isEmpty else {
            throw ExchangeRateError.currencyCodeMustNotBeEmpty
        }
        guard normalizedBase != normalizedQuote else {
            throw ExchangeRateError.sameCurrency(normalizedBase)
        }
        guard rate > .zero else {
            throw ExchangeRateError.rateMustBePositive
        }

        self.base = normalizedBase
        self.quote = normalizedQuote
        self.rate = rate
        self.publishedOn = publishedOn
    }

    public func convert(_ amount: Decimal) -> Decimal {
        amount * rate
    }
}

public enum ExchangeRateError: Error, Equatable, Sendable {
    case currencyCodeMustNotBeEmpty
    case sameCurrency(String)
    case rateMustBePositive
    case rateNotAvailable(base: String, quote: String)
    case providerUnavailable
}
