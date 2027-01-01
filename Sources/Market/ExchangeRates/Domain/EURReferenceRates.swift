import Foundation

public struct EURReferenceRates: Equatable, Sendable {
    public let publishedOn: Date
    private let unitsPerEUR: [String: Decimal]

    public init(publishedOn: Date, unitsPerEUR: [String: Decimal]) throws {
        var normalized: [String: Decimal] = [:]
        for (currency, rate) in unitsPerEUR {
            let code = CurrencyCodes.normalized(currency)
            guard !code.isEmpty else {
                throw ExchangeRateError.currencyCodeMustNotBeEmpty
            }
            guard rate > .zero else {
                throw ExchangeRateError.rateMustBePositive
            }
            normalized[code] = rate
        }

        self.publishedOn = publishedOn
        self.unitsPerEUR = normalized
    }

    public func rate(from base: String, to quote: String) throws -> ExchangeRate {
        let normalizedBase = CurrencyCodes.normalized(base)
        let normalizedQuote = CurrencyCodes.normalized(quote)
        guard !normalizedBase.isEmpty, !normalizedQuote.isEmpty else {
            throw ExchangeRateError.currencyCodeMustNotBeEmpty
        }
        guard normalizedBase != normalizedQuote else {
            throw ExchangeRateError.sameCurrency(normalizedBase)
        }
        guard
            let baseUnits = units(of: normalizedBase),
            let quoteUnits = units(of: normalizedQuote)
        else {
            throw ExchangeRateError.rateNotAvailable(base: normalizedBase, quote: normalizedQuote)
        }

        return try ExchangeRate(
            base: normalizedBase,
            quote: normalizedQuote,
            rate: quoteUnits / baseUnits,
            publishedOn: publishedOn
        )
    }

    private func units(of currency: String) -> Decimal? {
        currency == CurrencyCodes.eur ? 1 : unitsPerEUR[currency]
    }
}
