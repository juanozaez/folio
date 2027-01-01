import Foundation
import StockPrice
import Testing

@Test func inMemoryProviderQuotesTheSampleTickersWithoutNetwork() async throws {
    let provider = InMemoryMarketPriceProvider()

    let aapl = try await provider.currentPrice(forTicker: "AAPL")
    let asml = try await provider.currentPrice(forTicker: "ASML")

    #expect(aapl.price == decimal("232.50"))
    #expect(aapl.currencyCode == "USD")
    #expect(asml.price == decimal("640.00"))
    #expect(asml.currencyCode == "EUR")
}

@Test func inMemoryProviderReportsAnUnknownTickerAsUnavailable() async {
    let provider = InMemoryMarketPriceProvider()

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
