import Foundation
import Testing
@testable import StockPrice

@Test func yahooProviderReturnsTheQuotedPriceInTheQuotedCurrency() async throws {
    let (provider, _) = providerQuerying(
        with: .reply(statusCode: 200, body: YahooQuoteFixtures.quote(marketPrice: "640.12"))
    )

    let price = try await provider.currentPrice(forTicker: "AMS:ASML")

    #expect(price.price == decimal("640.12"))
    #expect(price.currencyCode == "EUR")
}

@Test func yahooProviderAsksForTheDailyChartOfTheResolvedSymbol() async throws {
    let (provider, transport) = providerQuerying(
        with: .reply(statusCode: 200, body: YahooQuoteFixtures.quote(marketPrice: "640.12"))
    )

    _ = try await provider.currentPrice(forTicker: "AMS:ASML")

    #expect(transport.requestedURLs.first?.path == "/v8/finance/chart/ASML.AS")
    #expect(transport.requestedURLs.first?.query == "interval=1d&range=1d")
}

@Test func yahooProviderResolvesVenuePrefixedTickersToProviderSymbols() async throws {
    let cases = [
        ("AMS:ASML", "ASML.AS"),
        ("TSE:7203", "7203.T"),
        ("STO:VIT-B", "VIT-B.ST"),
        ("FRA:AO2", "AO2.F"),
        ("MAD:SAN", "SAN.MC"),
        ("NYSE:IBM", "IBM"),
        ("AAPL", "AAPL"),
        ("ams:asml", "ASML.AS"),
    ]

    for (ticker, symbol) in cases {
        let (provider, transport) = providerQuerying(
            with: .reply(statusCode: 200, body: YahooQuoteFixtures.quote(marketPrice: "10.00"))
        )

        _ = try await provider.currentPrice(forTicker: ticker)

        #expect(transport.requestedURLs.first?.path == "/v8/finance/chart/" + symbol)
    }
}

@Test func yahooProviderFallsBackToTheLastCloseWhenTheMarketPriceIsMissing() async throws {
    let (provider, _) = providerQuerying(
        with: .reply(
            statusCode: 200,
            body: YahooQuoteFixtures.quote(currency: "USD", closes: ["231.40", "null", "232.50"])
        )
    )

    let price = try await provider.currentPrice(forTicker: "NASDAQ:AAPL")

    #expect(price.price == decimal("232.50"))
    #expect(price.currencyCode == "USD")
}

@Test func yahooProviderReportsAnUnknownVenueAsAnUnavailablePrice() async {
    let (provider, _) = providerQuerying(
        with: .reply(statusCode: 200, body: YahooQuoteFixtures.quote(marketPrice: "10.00"))
    )

    await #expect(throws: MarketPriceError.priceNotAvailable(ticker: "XYZ:ASML")) {
        try await provider.currentPrice(forTicker: "XYZ:ASML")
    }
}

@Test func yahooProviderReportsADelistedSymbolAsAnUnavailablePrice() async {
    let (provider, _) = providerQuerying(
        with: .reply(statusCode: 200, body: YahooQuoteFixtures.delistedSymbol)
    )

    await #expect(throws: MarketPriceError.priceNotAvailable(ticker: "AMS:OLD")) {
        try await provider.currentPrice(forTicker: "AMS:OLD")
    }
}

@Test func yahooProviderReportsAnEmptySeriesAsAnUnavailablePrice() async {
    let (provider, _) = providerQuerying(
        with: .reply(statusCode: 200, body: YahooQuoteFixtures.quote(currency: "EUR", closes: ["null"]))
    )

    await #expect(throws: MarketPriceError.priceNotAvailable(ticker: "AMS:ASML")) {
        try await provider.currentPrice(forTicker: "AMS:ASML")
    }
}

@Test func yahooProviderReportsAThrottledRequestAsAProviderFailure() async {
    let (provider, _) = providerQuerying(
        with: .reply(statusCode: 429, body: YahooQuoteFixtures.throttled)
    )

    await #expect(throws: MarketPriceError.providerUnavailable(ticker: "AMS:ASML")) {
        try await provider.currentPrice(forTicker: "AMS:ASML")
    }
}

@Test func yahooProviderReportsAServerErrorAsAProviderFailure() async {
    let (provider, _) = providerQuerying(with: .reply(statusCode: 503, body: Data()))

    await #expect(throws: MarketPriceError.providerUnavailable(ticker: "AMS:ASML")) {
        try await provider.currentPrice(forTicker: "AMS:ASML")
    }
}

@Test func yahooProviderReportsAMissingSymbolAsAnUnavailablePrice() async {
    let (provider, _) = providerQuerying(with: .reply(statusCode: 404, body: Data()))

    await #expect(throws: MarketPriceError.priceNotAvailable(ticker: "AMS:ASML")) {
        try await provider.currentPrice(forTicker: "AMS:ASML")
    }
}

@Test func yahooProviderReportsANetworkFailureAsAProviderFailure() async {
    let (provider, _) = providerQuerying(with: .networkFailure)

    await #expect(throws: MarketPriceError.providerUnavailable(ticker: "AMS:ASML")) {
        try await provider.currentPrice(forTicker: "AMS:ASML")
    }
}

@Test func yahooProviderReportsAResponseWithoutCurrencyAsAProviderFailure() async {
    let (provider, _) = providerQuerying(
        with: .reply(statusCode: 200, body: YahooQuoteFixtures.quote(currency: nil, marketPrice: "640.12"))
    )

    await #expect(throws: MarketPriceError.providerUnavailable(ticker: "AMS:ASML")) {
        try await provider.currentPrice(forTicker: "AMS:ASML")
    }
}

@Test func yahooProviderReportsAnUnreadableBodyAsAProviderFailure() async {
    let (provider, _) = providerQuerying(
        with: .reply(statusCode: 200, body: YahooQuoteFixtures.throttled)
    )

    await #expect(throws: MarketPriceError.providerUnavailable(ticker: "AMS:ASML")) {
        try await provider.currentPrice(forTicker: "AMS:ASML")
    }
}

private func providerQuerying(
    with outcome: RecordingPriceTransport.Outcome
) -> (YahooMarketPriceProvider, RecordingPriceTransport) {
    let transport = RecordingPriceTransport(outcome: outcome)
    return (YahooMarketPriceProvider(transport: transport.transport()), transport)
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in test fixture: \(value)")
    }
    return amount
}
