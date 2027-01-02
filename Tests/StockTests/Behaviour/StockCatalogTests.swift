import Foundation
@testable import Stock
import Testing

@Test func theCatalogKnowsTheSampleStocksWithTheirLogo() throws {
    let catalog = InMemoryStockCatalog()

    for ticker in ["AAPL", "MSFT", "NVDA", "ASML"] {
        let stock = try #require(catalog.stock(forTicker: ticker), "Missing stock for \(ticker)")
        #expect(stock.name != ticker)
        #expect(stock.logoURL != nil, "Missing logo for \(ticker)")
    }
}

@Test func theCatalogLooksTickersUpIgnoringCaseAndSurroundingSpaces() {
    let catalog = InMemoryStockCatalog()

    #expect(catalog.stock(forTicker: " aapl ") == catalog.stock(forTicker: "AAPL"))
    #expect(catalog.stock(forTicker: "AAPL")?.name == "Apple Inc.")
}

@Test func aTickerOutsideTheCatalogHasNoStock() {
    let catalog = InMemoryStockCatalog()

    #expect(catalog.stock(forTicker: "FOLIO") == nil)
    #expect(catalog.stock(forTicker: "   ") == nil)
}

@Test func theCatalogKeepsTheStocksItWasBuiltWith() throws {
    let stock = try Stock(ticker: "FOL", name: "Folio S.A.")

    #expect(InMemoryStockCatalog(stocks: [stock]).stock(forTicker: "fol") == stock)
    #expect(InMemoryStockCatalog(stocks: [stock]).stock(forTicker: "AAPL") == nil)
}

@Test func everyLogoFollowsTheSameCanvasFormat() throws {
    let logos = StockLogos.urls()

    #expect(!logos.isEmpty)
    for url in logos {
        let side = try canvasSide(of: url)
        #expect(side == 128, "\(url.lastPathComponent) is not a 128 pt square")
    }
}

private func canvasSide(of url: URL) throws -> Int? {
    let data = try Data(contentsOf: url)
    guard data.count >= 24 else {
        return nil
    }
    let width = data[16..<20].reduce(0) { $0 << 8 | Int($1) }
    let height = data[20..<24].reduce(0) { $0 << 8 | Int($1) }
    return width == height ? width : nil
}
