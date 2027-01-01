import ExchangeRates
import Foundation

public struct FakeExchangeRateProvider: ExchangeRateProvider {
    private struct Pair: Hashable {
        let base: String
        let quote: String
    }

    private let rates: [Pair: Decimal]
    private let publishedOn: Date

    public init(
        rates: [(base: String, quote: String, rate: Decimal)] = [],
        publishedOn: Date = Date(timeIntervalSince1970: 1_798_675_200)
    ) {
        self.rates = Dictionary(
            uniqueKeysWithValues: rates.map { rate in
                let key = Pair(base: rate.base.uppercased(), quote: rate.quote.uppercased())
                return (key, rate.rate)
            }
        )
        self.publishedOn = publishedOn
    }

    public func rate(from base: String, to quote: String) async throws -> ExchangeRate {
        let key = Pair(base: base.uppercased(), quote: quote.uppercased())
        guard let rate = rates[key] else {
            throw ExchangeRateError.rateNotAvailable(base: key.base, quote: key.quote)
        }
        return try ExchangeRate(base: key.base, quote: key.quote, rate: rate, publishedOn: publishedOn)
    }
}
