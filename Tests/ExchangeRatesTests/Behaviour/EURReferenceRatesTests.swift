import Foundation
import Testing
@testable import ExchangeRates

@Test func referenceRatesQuoteACurrencyAgainstTheEuro() throws {
    let rates = try RateFixtures.referenceRates()

    let eurToUSD = try rates.rate(from: "EUR", to: "USD")
    let eurToSEK = try rates.rate(from: "EUR", to: "SEK")

    #expect(eurToUSD.rate == decimal("1.25"))
    #expect(eurToSEK.rate == decimal("11.00"))
    #expect(eurToUSD.base == "EUR")
    #expect(eurToUSD.quote == "USD")
    #expect(eurToUSD.publishedOn == RateFixtures.publishedOn)
}

@Test func referenceRatesInvertTheEuroQuote() throws {
    let rates = try RateFixtures.referenceRates()

    let usdToEUR = try rates.rate(from: "USD", to: "EUR")

    #expect(usdToEUR.rate == decimal("0.8"))
    #expect(usdToEUR.base == "USD")
    #expect(usdToEUR.quote == "EUR")
}

@Test func referenceRatesCrossTwoCurrenciesThatAreNotTheEuro() throws {
    let rates = try RateFixtures.referenceRates()

    let usdToSEK = try rates.rate(from: "USD", to: "SEK")
    let cadToAUD = try rates.rate(from: "CAD", to: "AUD")

    #expect(usdToSEK.rate == decimal("8.8"))
    #expect(abs(cadToAUD.rate - decimal("1.0666666667")) < decimal("0.0000000001"))
}

@Test func referenceRatesReportACurrencyWithoutAQuote() throws {
    let rates = try RateFixtures.referenceRates()

    #expect(throws: ExchangeRateError.rateNotAvailable(base: "GBP", quote: "EUR")) {
        try rates.rate(from: "GBP", to: "EUR")
    }
}

@Test func referenceRatesRejectTheSameCurrencyOnBothSides() throws {
    let rates = try RateFixtures.referenceRates()

    #expect(throws: ExchangeRateError.sameCurrency("EUR")) {
        try rates.rate(from: "EUR", to: "eur")
    }
}

@Test func referenceRatesRejectANonPositiveQuote() {
    #expect(throws: ExchangeRateError.rateMustBePositive) {
        try EURReferenceRates(
            publishedOn: RateFixtures.publishedOn,
            unitsPerEUR: ["USD": decimal("0")]
        )
    }
}
