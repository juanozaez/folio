import Foundation
import Testing
@testable import ExchangeRates

@Test func exchangeRateNormalizesTheCurrencyCodes() throws {
    let rate = try ExchangeRate(
        base: " usd ",
        quote: "eur",
        rate: decimal("0.8"),
        publishedOn: RateFixtures.publishedOn
    )

    #expect(rate.base == "USD")
    #expect(rate.quote == "EUR")
    #expect(rate.publishedOn == RateFixtures.publishedOn)
}

@Test func exchangeRateRejectsAnEmptyCurrencyCode() {
    #expect(throws: ExchangeRateError.currencyCodeMustNotBeEmpty) {
        try ExchangeRate(
            base: "  ",
            quote: "EUR",
            rate: decimal("0.8"),
            publishedOn: RateFixtures.publishedOn
        )
    }
}

@Test func exchangeRateRejectsTheSameCurrencyOnBothSides() {
    #expect(throws: ExchangeRateError.sameCurrency("USD")) {
        try ExchangeRate(
            base: "USD",
            quote: "usd",
            rate: decimal("1"),
            publishedOn: RateFixtures.publishedOn
        )
    }
}

@Test func exchangeRateRejectsANonPositiveRate() {
    for rate in ["0", "-1.25"] {
        #expect(throws: ExchangeRateError.rateMustBePositive) {
            try ExchangeRate(
                base: "USD",
                quote: "EUR",
                rate: decimal(rate),
                publishedOn: RateFixtures.publishedOn
            )
        }
    }
}

@Test func exchangeRateConvertsAnAmountWithoutRounding() throws {
    let rate = try ExchangeRate(
        base: "USD",
        quote: "EUR",
        rate: decimal("0.8333"),
        publishedOn: RateFixtures.publishedOn
    )

    #expect(rate.convert(decimal("3")) == decimal("2.4999"))
    #expect(rate.convert(decimal("1234.56")) == decimal("1028.758848"))
}
