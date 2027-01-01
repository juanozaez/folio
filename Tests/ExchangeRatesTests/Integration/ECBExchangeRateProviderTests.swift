import Foundation
import Testing
@testable import ExchangeRates

@Test func ecbProviderConvertsADollarToEuro() async throws {
    let (provider, _) = providerReplying(
        with: .reply(statusCode: 200, body: ECBFileFixtures.daily())
    )

    let usdToEUR = try await provider.rate(from: "USD", to: "EUR")

    #expect(usdToEUR.rate == decimal("0.8"))
    #expect(usdToEUR.base == "USD")
    #expect(usdToEUR.quote == "EUR")
    #expect(usdToEUR.publishedOn == RateFixtures.publishedOn)
}

@Test func ecbProviderReturnsTheQuoteTheSourcePublishesForTheEuro() async throws {
    let (provider, _) = providerReplying(
        with: .reply(statusCode: 200, body: ECBFileFixtures.daily())
    )

    let eurToSEK = try await provider.rate(from: "EUR", to: "SEK")

    #expect(eurToSEK.rate == decimal("11.00"))
}

@Test func ecbProviderCrossesTwoCurrenciesThatAreNotTheEuro() async throws {
    let (provider, _) = providerReplying(
        with: .reply(statusCode: 200, body: ECBFileFixtures.daily())
    )

    let usdToAUD = try await provider.rate(from: "USD", to: "AUD")
    let sekToUSD = try await provider.rate(from: "SEK", to: "USD")

    #expect(usdToAUD.rate == decimal("1.28"))
    #expect(abs(sekToUSD.rate - decimal("0.1136363636")) < decimal("0.0000000001"))
}

@Test func ecbProviderRequestsTheDailyReferenceSeriesOfTheSupportedCurrencies() async throws {
    let (provider, sender) = providerReplying(
        with: .reply(statusCode: 200, body: ECBFileFixtures.daily())
    )

    _ = try await provider.rate(from: "USD", to: "EUR")

    let url = try #require(sender.requestedURLs.first)
    #expect(url.scheme == "https")
    #expect(url.host == "data-api.ecb.europa.eu")
    #expect(url.path == "/service/data/EXR/D.USD+CAD+AUD+SEK.EUR.SP00.A")
    #expect(url.query == "lastNObservations=1&format=csvdata")
}

@Test func ecbProviderConvertsWithTheSampleCurrenciesOfTheCard() async throws {
    let (provider, _) = providerReplying(
        with: .reply(statusCode: 200, body: ECBFileFixtures.daily())
    )

    for currency in ["USD", "CAD", "AUD", "SEK"] {
        let rateToEUR = try await provider.rate(from: currency, to: "EUR")

        #expect(rateToEUR.base == currency)
        #expect(rateToEUR.quote == "EUR")
        #expect(rateToEUR.rate > .zero)
    }
}

@Test func ecbProviderReportsACurrencyWithoutAQuoteAsUnavailable() async {
    let (provider, _) = providerReplying(
        with: .reply(statusCode: 200, body: ECBFileFixtures.daily())
    )

    await #expect(throws: ExchangeRateError.rateNotAvailable(base: "GBP", quote: "EUR")) {
        try await provider.rate(from: "GBP", to: "EUR")
    }
}

@Test func ecbProviderReportsTheSameCurrencyOnBothSidesAsAnError() async {
    let (provider, _) = providerReplying(
        with: .reply(statusCode: 200, body: ECBFileFixtures.daily())
    )

    await #expect(throws: ExchangeRateError.sameCurrency("USD")) {
        try await provider.rate(from: "USD", to: "usd")
    }
}

@Test func ecbProviderReportsAServerErrorAsAProviderFailure() async {
    let (provider, _) = providerReplying(with: .reply(statusCode: 503, body: Data()))

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "EUR")
    }
}

@Test func ecbProviderReportsANetworkFailureAsAProviderFailure() async {
    let (provider, _) = providerReplying(with: .networkFailure)

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "EUR")
    }
}

@Test func ecbProviderReportsAnEmptyFileAsAProviderFailure() async {
    let (provider, _) = providerReplying(with: .reply(statusCode: 200, body: Data()))

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "EUR")
    }
}

@Test func ecbProviderReportsAFileWithoutTheObservationColumnsAsAProviderFailure() async {
    let file = ECBFileFixtures.file(
        header: ECBFileFixtures.headerWithoutObservationValue,
        rows: [("USD", ECBFileFixtures.day, "1.25")]
    )
    let (provider, _) = providerReplying(with: .reply(statusCode: 200, body: file))

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "EUR")
    }
}

@Test func ecbProviderReportsRowsFromDifferentDaysAsAProviderFailure() async {
    let file = ECBFileFixtures.file(
        header: ECBFileFixtures.standardHeader,
        rows: [
            ("USD", ECBFileFixtures.day, "1.25"),
            ("SEK", "2020-10-30", "11.00"),
        ]
    )
    let (provider, _) = providerReplying(with: .reply(statusCode: 200, body: file))

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "SEK")
    }
}

@Test func ecbProviderReportsANonNumericRateAsAProviderFailure() async {
    let file = ECBFileFixtures.file(
        header: ECBFileFixtures.standardHeader,
        rows: [("USD", ECBFileFixtures.day, "n/a")]
    )
    let (provider, _) = providerReplying(with: .reply(statusCode: 200, body: file))

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "EUR")
    }
}

@Test func ecbProviderReportsANonPositiveRateAsAProviderFailure() async {
    let file = ECBFileFixtures.file(
        header: ECBFileFixtures.standardHeader,
        rows: [("USD", ECBFileFixtures.day, "0")]
    )
    let (provider, _) = providerReplying(with: .reply(statusCode: 200, body: file))

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "EUR")
    }
}

@Test func ecbProviderReportsAnUnreadableFileAsAProviderFailure() async {
    let (provider, _) = providerReplying(
        with: .reply(statusCode: 200, body: Data([0xFF, 0xFE, 0xFD]))
    )

    await #expect(throws: ExchangeRateError.providerUnavailable) {
        try await provider.rate(from: "USD", to: "EUR")
    }
}

private func providerReplying(
    with outcome: RecordingHTTPSender.Outcome
) -> (ECBExchangeRateProvider, RecordingHTTPSender) {
    let sender = RecordingHTTPSender(outcome: outcome)
    return (ECBExchangeRateProvider(sender: sender.sender()), sender)
}
