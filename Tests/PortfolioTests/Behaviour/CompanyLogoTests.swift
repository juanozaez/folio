import Foundation
import Position
@testable import Portfolio
import Testing

@Test func everyCompanyOfTheSamplePortfolioHasALogo() {
    for ticker in ["AAPL", "MSFT", "NVDA", "ASML"] {
        #expect(CompanyDirectory.logoURL(forTicker: ticker) != nil, "Missing logo for \(ticker)")
    }
}

@Test func aTickerWithoutALogoResolvesToNone() {
    #expect(CompanyDirectory.logoURL(forTicker: "FOLIO") == nil)
}

@Test func anEmptyTickerHasNoLogo() {
    #expect(CompanyDirectory.logoURL(forTicker: "   ") == nil)
}

@Test func theLogoLookupIgnoresCaseAndSurroundingSpaces() {
    #expect(
        CompanyDirectory.logoURL(forTicker: " aapl ") == CompanyDirectory.logoURL(forTicker: "AAPL")
    )
}

@Test func theSummaryCarriesTheLogoOfItsTicker() throws {
    let position = try Position(
        id: PositionID(rawValue: UUID()),
        ticker: "AAPL",
        quantity: Decimal(10),
        purchasePrice: Decimal(100),
        currentPrice: Decimal(110),
        currencyCode: "USD"
    )

    #expect(PositionSummary(position).logoURL == CompanyDirectory.logoURL(forTicker: "AAPL"))
}

@Test func theSummaryOfATickerWithoutALogoHasNone() throws {
    let position = try Position(
        id: PositionID(rawValue: UUID()),
        ticker: "FOLIO",
        quantity: Decimal(10),
        purchasePrice: Decimal(100),
        currentPrice: Decimal(110),
        currencyCode: "USD"
    )

    #expect(PositionSummary(position).logoURL == nil)
}
