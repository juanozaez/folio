public protocol MarketPriceProvider: Sendable {
    func currentPrice(forTicker ticker: String) async throws -> MarketPrice
}
