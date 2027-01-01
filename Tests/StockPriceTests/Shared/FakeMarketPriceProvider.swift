import StockPrice

public actor FakeMarketPriceProvider: MarketPriceProvider {
    private let prices: [String: MarketPrice]

    public init(prices: [String: MarketPrice] = [:]) {
        self.prices = prices
    }

    public func currentPrice(forTicker ticker: String) async throws -> MarketPrice {
        guard let price = prices[ticker] else {
            throw MarketPriceError.priceNotAvailable(ticker: ticker)
        }
        return price
    }
}
