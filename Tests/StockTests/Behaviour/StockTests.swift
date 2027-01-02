@testable import Stock
import Testing

@Test func aStockNormalisesItsTickerAndName() throws {
    let stock = try Stock(ticker: " aapl ", name: "  Apple Inc.  ")

    #expect(stock.ticker == "AAPL")
    #expect(stock.name == "Apple Inc.")
}

@Test func aStockWithoutATickerIsRejected() {
    #expect(throws: StockError.tickerMustNotBeEmpty) {
        try Stock(ticker: "   ", name: "Apple Inc.")
    }
}

@Test func aStockWithoutANameIsRejected() {
    #expect(throws: StockError.nameMustNotBeEmpty) {
        try Stock(ticker: "AAPL", name: "  ")
    }
}

@Test func aStockKeepsTheLogoItWasGiven() throws {
    let logoURL = try #require(StockLogos.url(forTicker: "AAPL"))
    let withLogo = try Stock(ticker: "AAPL", name: "Apple Inc.", logoURL: logoURL)
    let withoutLogo = try Stock(ticker: "AAPL", name: "Apple Inc.")

    #expect(withLogo.logoURL == logoURL)
    #expect(withoutLogo.logoURL == nil)
}
