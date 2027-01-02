import Foundation
import Position

struct PositionSummary: Identifiable, Equatable, Sendable {
    let id: PositionID
    let ticker: String
    let companyName: String
    let logoURL: URL?
    let quantity: Decimal
    let price: Decimal
    let currencyCode: String
    let priceInEUR: Decimal?
    let investedInEUR: Decimal?
    let valueInEUR: Decimal?
    let performance: Performance?

    init(_ position: Position) {
        id = position.id
        ticker = position.ticker
        companyName = CompanyDirectory.name(forTicker: position.ticker)
        logoURL = CompanyDirectory.logoURL(forTicker: position.ticker)
        quantity = position.quantity
        price = position.currentPrice
        currencyCode = position.currencyCode
        priceInEUR = position.currentPriceInEUR
        investedInEUR = position.investedInEUR
        valueInEUR = position.positionValueInEUR
        performance = Performance.between(invested: position.investedInEUR, value: position.positionValueInEUR)
    }
}
