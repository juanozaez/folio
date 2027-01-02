public protocol StockCatalog: Sendable {
    func stock(forTicker ticker: String) -> Stock?
}
