import StockPrices

public actor FakeStockPriceProvider: StockPriceProvider {
    private let prices: [String: StockPrice]

    public init(prices: [String: StockPrice] = [:]) {
        self.prices = prices
    }

    public func currentPrice(forTicker ticker: String) async throws -> StockPrice {
        guard let price = prices[ticker] else {
            throw StockPriceError.priceNotAvailable(ticker: ticker)
        }
        return price
    }
}
