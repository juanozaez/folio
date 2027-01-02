public protocol StockProvider: Sendable {
    func stock(forTicker ticker: String) async throws -> Stock
}
