import Stock
import Testing

@Test func theCompositeTakesThePriceFromThePriceProvider() async throws {
    let provider = CompositeStockProvider(prices: StubPrices(prices: ["AAPL": try StockPrice(price: 232.5, currencyCode: "USD")]))

    let stock = try await provider.stock(forTicker: "AAPL")

    #expect(stock.ticker == "AAPL")
    #expect(stock.name == "Apple Inc.")
    #expect(stock.logoURL != nil)
    #expect(stock.price?.price == 232.5)
    #expect(stock.price?.currencyCode == "USD")
}

@Test func theCompositeKeepsTheStockWithoutAPriceWhenThereIsNoQuote() async throws {
    let provider = CompositeStockProvider(prices: StubPrices(prices: [:]))

    let stock = try await provider.stock(forTicker: "AAPL")

    #expect(stock.name == "Apple Inc.")
    #expect(stock.logoURL != nil)
    #expect(stock.price == nil)
}

@Test func aTickerOutsideTheCatalogKeepsItsTickerAsNameAndHasNoLogo() async throws {
    let provider = CompositeStockProvider(prices: StubPrices(prices: [:]))

    let stock = try await provider.stock(forTicker: " folio ")

    #expect(stock.ticker == "FOLIO")
    #expect(stock.name == "FOLIO")
    #expect(stock.logoURL == nil)
}

private struct StubPrices: StockPriceProvider {
    let prices: [String: StockPrice]

    func currentPrice(forTicker ticker: String) async throws -> StockPrice {
        guard let price = prices[ticker] else {
            throw StockPriceError.priceNotAvailable(ticker: ticker)
        }
        return price
    }
}
