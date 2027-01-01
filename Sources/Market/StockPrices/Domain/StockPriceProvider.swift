public protocol StockPriceProvider: Sendable {
    func currentPrice(forTicker ticker: String) async throws -> StockPrice
}
