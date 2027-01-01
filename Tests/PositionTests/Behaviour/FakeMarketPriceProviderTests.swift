import Foundation
import Position
import Testing

@Test func fakeMarketPriceProviderReturnsTheConfiguredQuote() async throws {
    let provider = FakeMarketPriceProvider(
        prices: ["AAPL": try MarketPrice(price: decimal("232.50"), currencyCode: "USD")]
    )

    let quote = try await provider.currentPrice(forTicker: "AAPL")

    #expect(quote.price == decimal("232.50"))
    #expect(quote.currencyCode == "USD")
    #expect(await provider.requestedTickers == ["AAPL"])
}

@Test func fakeMarketPriceProviderReportsAnUnavailableTicker() async {
    let provider = FakeMarketPriceProvider()

    await #expect(throws: MarketPriceError.priceNotAvailable(ticker: "TSLA")) {
        try await provider.currentPrice(forTicker: "TSLA")
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in test fixture: \(value)")
    }
    return amount
}
