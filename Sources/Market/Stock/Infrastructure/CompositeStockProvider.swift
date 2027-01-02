public struct CompositeStockProvider: StockProvider {
    private let prices: any StockPriceProvider
    private let stocks: any StockCatalog

    public init(prices: any StockPriceProvider, stocks: any StockCatalog = InMemoryStockCatalog()) {
        self.prices = prices
        self.stocks = stocks
    }

    public func stock(forTicker ticker: String) async throws -> Stock {
        let known = stocks.stock(forTicker: ticker)
        return try Stock(
            ticker: ticker,
            name: known?.name ?? Stock.normalizedTicker(ticker),
            logoURL: known?.logoURL,
            price: try await price(forTicker: ticker)
        )
    }

    private func price(forTicker ticker: String) async throws -> StockPrice? {
        do {
            return try await prices.currentPrice(forTicker: ticker)
        } catch {
            try Task.checkCancellation()
            return nil
        }
    }
}
