import Position

public actor FakeMarketPriceProvider: MarketPriceProvider {
    public private(set) var requestedTickers: [String] = []
    private let prices: [String: MarketPrice]

    public init(prices: [String: MarketPrice] = [:]) {
        self.prices = prices
    }

    public func currentPrice(forTicker ticker: String) async throws -> MarketPrice {
        requestedTickers.append(ticker)
        guard let price = prices[ticker] else {
            throw MarketPriceError.priceNotAvailable(ticker: ticker)
        }
        return price
    }
}
