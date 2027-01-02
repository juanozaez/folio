import Foundation

public struct InMemoryStockCatalog: StockCatalog {
    private let stocks: [String: Stock]

    public init() {
        stocks = Self.sampleStocks().reduce(into: [:]) { $0[$1.ticker] = $1 }
    }

    public init(stocks: [Stock]) {
        self.stocks = stocks.reduce(into: [:]) { $0[$1.ticker] = $1 }
    }

    public func stock(forTicker ticker: String) -> Stock? {
        stocks[Stock.normalizedTicker(ticker)]
    }

    private static func sampleStocks() -> [Stock] {
        do {
            return try [
                Stock(ticker: "AAPL", name: "Apple Inc.", logoURL: StockLogos.url(forTicker: "AAPL")),
                Stock(ticker: "ASML", name: "ASML Holding", logoURL: StockLogos.url(forTicker: "ASML")),
                Stock(ticker: "MSFT", name: "Microsoft Corp.", logoURL: StockLogos.url(forTicker: "MSFT")),
                Stock(ticker: "NVDA", name: "NVIDIA Corp.", logoURL: StockLogos.url(forTicker: "NVDA")),
            ]
        } catch {
            preconditionFailure("Invalid value in the fixed sample stock catalog")
        }
    }
}
