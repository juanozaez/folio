import Stock

public struct FakeStockProvider: StockProvider {
    private let prices: [String: StockPrice]

    public init(prices: [String: StockPrice] = [:]) {
        self.prices = prices
    }

    public func stock(forTicker ticker: String) async throws -> Stock {
        try Stock(ticker: ticker, name: ticker, price: prices[ticker])
    }
}
