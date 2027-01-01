public struct ExchangeRatesToEUR: Sendable {
    private let provider: any ExchangeRateProvider

    public init(provider: any ExchangeRateProvider) {
        self.provider = provider
    }

    public func rates(for currencies: [String]) async throws -> [String: ExchangeRate] {
        let provider = self.provider
        return try await withThrowingTaskGroup(of: (String, ExchangeRate?).self) { group in
            for currency in Set(currencies.map(CurrencyCode.normalized)) where currency != CurrencyCode.eur {
                group.addTask {
                    do {
                        return (currency, try await provider.rate(from: currency, to: CurrencyCode.eur))
                    } catch {
                        try Task.checkCancellation()
                        return (currency, nil)
                    }
                }
            }

            var rates: [String: ExchangeRate] = [:]
            for try await (currency, rate) in group {
                if let rate {
                    rates[currency] = rate
                }
            }
            return rates
        }
    }
}
