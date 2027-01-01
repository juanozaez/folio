import CashDeposit
import ExchangeRates
import Foundation
@testable import Portfolio
import Position
import Testing

@Test func totalsAddEveryPositionInEURPlusTheCashBalance() throws {
    let totals = PortfolioTotals(
        positions: [
            try position(
                id: "00000000-0000-0000-0000-000000000201",
                quantity: Decimal(10),
                purchasePrice: Decimal(100),
                currentPrice: Decimal(12),
                currencyCode: "USD",
                exchangeRateToEUR: Decimal(0.5)
            ),
            try position(
                id: "00000000-0000-0000-0000-000000000202",
                quantity: Decimal(5),
                purchasePrice: Decimal(660),
                currentPrice: Decimal(640),
                currencyCode: "EUR"
            ),
        ],
        cash: Cash(available: Decimal(960))
    )

    #expect(totals.investedInEUR == Decimal(3_800))
    #expect(totals.cashInEUR == Decimal(960))
    #expect(totals.valueInEUR == Decimal(3_260))
}

@Test func totalsOfAnEmptyPortfolioAreZeroInvestedAndZeroValue() throws {
    let totals = PortfolioTotals(positions: [], cash: Cash(available: Decimal(500)))

    #expect(totals.investedInEUR == Decimal.zero)
    #expect(totals.cashInEUR == Decimal(500))
    #expect(totals.valueInEUR == Decimal.zero)
}

@Test func totalsKeepTheCashBalanceWhenAPositionHasNoEURValue() throws {
    let positionWithoutExchangeRate = try position(
        id: "00000000-0000-0000-0000-000000000203",
        quantity: Decimal(10),
        purchasePrice: Decimal(100),
        currentPrice: Decimal(12),
        currencyCode: "USD"
    )

    let totals = PortfolioTotals(
        positions: [positionWithoutExchangeRate],
        cash: Cash(available: Decimal(960))
    )

    #expect(totals.investedInEUR == nil)
    #expect(totals.cashInEUR == Decimal(960))
    #expect(totals.valueInEUR == nil)
}

@MainActor
@Test func headerTotalsAreUnknownUntilThePortfolioLoads() {
    let model = PortfolioMother.model()

    #expect(model.totals == nil)
}

@MainActor
@Test func headerTotalsAddThePositionsInEURAndTheCashBalance() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))

    let totals = try #require(model.totals)
    #expect(model.positions.allSatisfy { $0.investedInEUR != nil && $0.positionValueInEUR != nil })
    #expect(totals.cashInEUR == Decimal(10_960))
    #expect(totals.investedInEUR == model.positions.compactMap(\.investedInEUR).reduce(Decimal.zero, +))
    #expect(totals.valueInEUR == model.positions.compactMap(\.positionValueInEUR).reduce(Decimal.zero, +))
}

@MainActor
@Test func headerTotalsFollowEveryIncome() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))
    try await model.addDeposit(PortfolioMother.deposit(Decimal(500)))

    #expect(model.totals?.cashInEUR == Decimal(11_460))
}

private func position(
    id: String,
    quantity: Decimal,
    purchasePrice: Decimal,
    currentPrice: Decimal,
    currencyCode: String,
    exchangeRateToEUR: Decimal? = nil
) throws -> Position {
    guard let uuid = UUID(uuidString: id) else {
        preconditionFailure("Invalid UUID in the fixed test fixture: \(id)")
    }
    let exchangeRate = try exchangeRateToEUR.map { rate in
        try ExchangeRate(
            base: currencyCode,
            quote: CurrencyCode.eur,
            rate: rate,
            publishedOn: Date(timeIntervalSince1970: 1_798_675_200)
        )
    }
    return try Position(
        id: PositionID(rawValue: uuid),
        ticker: "AAPL",
        quantity: quantity,
        purchasePrice: purchasePrice,
        currentPrice: currentPrice,
        currencyCode: currencyCode,
        exchangeRateToEUR: exchangeRate
    )
}
