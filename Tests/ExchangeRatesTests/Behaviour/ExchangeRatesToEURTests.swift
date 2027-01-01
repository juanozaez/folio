import Foundation
import Testing
@testable import ExchangeRates
import ExchangeRatesTests

@Test func ratesReturnsTheRateToEURForEveryCurrencyAsked() async throws {
    let exchangeRates = ExchangeRatesToEUR(
        provider: FakeExchangeRateProvider(
            rates: [
                (base: "USD", quote: "EUR", rate: Decimal(string: "0.9")!),
                (base: "GBP", quote: "EUR", rate: Decimal(string: "1.2")!),
            ]
        )
    )

    let rates = try await exchangeRates.rates(for: ["USD", "GBP"])

    #expect(rates["USD"]?.rate == Decimal(string: "0.9")!)
    #expect(rates["GBP"]?.rate == Decimal(string: "1.2")!)
}

@Test func ratesDoesNotAskTheProviderForEUR() async throws {
    let exchangeRates = ExchangeRatesToEUR(provider: FakeExchangeRateProvider())

    let rates = try await exchangeRates.rates(for: ["EUR", "eur"])

    #expect(rates.isEmpty)
}

@Test func ratesOmitsTheCurrenciesWithoutARate() async throws {
    let exchangeRates = ExchangeRatesToEUR(
        provider: FakeExchangeRateProvider(
            rates: [(base: "USD", quote: "EUR", rate: Decimal(string: "0.9")!)]
        )
    )

    let rates = try await exchangeRates.rates(for: ["USD", "GBP"])

    #expect(rates.keys.sorted() == ["USD"])
}
