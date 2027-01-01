import Foundation
import Testing
@testable import ExchangeRates

@Test func inMemoryProviderQuotesTheSampleCurrenciesWithoutNetwork() async throws {
    let provider = InMemoryExchangeRateProvider()

    let eurToUSD = try await provider.rate(from: "EUR", to: "USD")

    #expect(eurToUSD.rate == decimal("1.0585"))
    #expect(eurToUSD.publishedOn == Date(timeIntervalSince1970: 1_798_675_200))
}

@Test func inMemoryProviderConvertsADollarToEuro() async throws {
    let provider = InMemoryExchangeRateProvider()

    let usdToEUR = try await provider.rate(from: "USD", to: "EUR")

    #expect(abs(usdToEUR.rate - decimal("0.944733")) < decimal("0.000001"))
}

@Test func inMemoryProviderReportsACurrencyWithoutAQuoteAsUnavailable() async {
    let provider = InMemoryExchangeRateProvider()

    await #expect(throws: ExchangeRateError.rateNotAvailable(base: "GBP", quote: "EUR")) {
        try await provider.rate(from: "GBP", to: "EUR")
    }
}
