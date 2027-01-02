import CashDeposit
import Foundation
import Position
@testable import Portfolio
import Stock
import Testing

@Test func performanceIsTheGainOfTheValueOverTheInvestedAmount() {
    let performance = Performance.between(invested: Decimal(1_000), value: Decimal(1_250))

    #expect(performance?.amount == Decimal(250))
    #expect(performance?.percentage == Decimal(25))
    #expect(performance?.isGain == true)
}

@Test func performanceIsALossWhenTheValueFallsBelowTheInvestedAmount() {
    let performance = Performance.between(invested: Decimal(1_000), value: Decimal(882.5))

    #expect(performance?.amount == Decimal(-117.5))
    #expect(performance?.percentage == Decimal(-11.75))
    #expect(performance?.isGain == false)
}

@Test func performanceNeedsAnInvestedAmountAndAValue() {
    #expect(Performance.between(invested: nil, value: Decimal(1_250)) == nil)
    #expect(Performance.between(invested: Decimal(1_000), value: nil) == nil)
    #expect(Performance.between(invested: .zero, value: Decimal(1_250)) == nil)
}

@Test func totalsCarryThePerformanceOfThePortfolio() throws {
    let totals = PortfolioTotals(
        positions: [
            try position(
                ticker: "AAPL",
                quantity: Decimal(5),
                purchasePrice: Decimal(100),
                currentPrice: Decimal(120),
                currencyCode: "EUR"
            )
        ],
        cash: Cash(available: Decimal(500), deposited: Decimal(1_000))
    )

    #expect(totals.valueInEUR == Decimal(1_100))
    #expect(totals.performance?.amount == Decimal(100))
    #expect(totals.performance?.percentage == Decimal(10))
}

@Test func totalsWithoutAValueHaveNoPerformance() {
    let totals = PortfolioTotals(
        positions: [],
        cash: Cash(available: nil, deposited: Decimal(1_000))
    )

    #expect(totals.performance == nil)
}

@Test func summaryCarriesThePositionAndItsPerformance() throws {
    let summary = PositionSummary(
        try position(
            ticker: "AAPL",
            quantity: Decimal(5),
            purchasePrice: Decimal(100),
            currentPrice: Decimal(120),
            currencyCode: "EUR"
        ),
        stock: InMemoryStockCatalog().stock(forTicker: "AAPL")
    )

    #expect(summary.ticker == "AAPL")
    #expect(summary.companyName == "Apple Inc.")
    #expect(summary.quantity == Decimal(5))
    #expect(summary.price == Decimal(120))
    #expect(summary.priceInEUR == Decimal(120))
    #expect(summary.investedInEUR == Decimal(500))
    #expect(summary.valueInEUR == Decimal(600))
    #expect(summary.performance?.amount == Decimal(100))
    #expect(summary.performance?.percentage == Decimal(20))
}

@Test func summaryWithoutAValueInEURHasNoPerformance() throws {
    let summary = PositionSummary(
        try position(
            ticker: "MSFT",
            quantity: Decimal(5),
            purchasePrice: Decimal(100),
            currentPrice: Decimal(120),
            currencyCode: "USD"
        ),
        stock: InMemoryStockCatalog().stock(forTicker: "MSFT")
    )

    #expect(summary.companyName == "Microsoft Corp.")
    #expect(summary.priceInEUR == nil)
    #expect(summary.performance == nil)
}

@Test func aSummaryOfATickerOutsideTheCatalogKeepsItsTicker() throws {
    let summary = PositionSummary(
        try position(
            ticker: "FOL",
            quantity: Decimal(1),
            purchasePrice: Decimal(10),
            currentPrice: Decimal(10),
            currencyCode: "EUR"
        ),
        stock: InMemoryStockCatalog().stock(forTicker: "FOL")
    )

    #expect(summary.companyName == "FOL")
    #expect(summary.logoURL == nil)
}

@MainActor
@Test func summariesFollowTheLoadedPositions() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))

    #expect(model.summaries.count == model.positions.count)
    #expect(model.summaries.allSatisfy { $0.performance != nil })
}

private func position(
    ticker: String,
    quantity: Decimal,
    purchasePrice: Decimal,
    currentPrice: Decimal,
    currencyCode: String
) throws -> Position {
    try Position(
        id: PositionID(rawValue: UUID()),
        ticker: ticker,
        quantity: quantity,
        purchasePrice: purchasePrice,
        currentPrice: currentPrice,
        currencyCode: currencyCode
    )
}
