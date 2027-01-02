import CashDeposit
import ExchangeRates
import Foundation
import Position
@testable import Portfolio
import Stock
import Testing

@Test func totalsTakeTheDepositedAmountAsTheInvestedTotal() throws {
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
        cash: Cash(available: Decimal(960), deposited: Decimal(4_500))
    )

    #expect(totals.investedInEUR == Decimal(4_500))
    #expect(totals.cashInEUR == Decimal(960))
    #expect(totals.valueInEUR == Decimal(4_220))
}

@Test func totalsOfAnEmptyPortfolioAreTheDepositsAndTheCash() throws {
    let totals = PortfolioTotals(
        positions: [],
        cash: Cash(available: Decimal(500), deposited: Decimal(1_000))
    )

    #expect(totals.investedInEUR == Decimal(1_000))
    #expect(totals.cashInEUR == Decimal(500))
    #expect(totals.valueInEUR == Decimal(500))
}

@Test func totalsKeepTheDepositsAndTheCashWhenAPositionHasNoEURValue() throws {
    let positionWithoutExchangeRate = try position(
        id: "00000000-0000-0000-0000-000000000203",
        quantity: Decimal(10),
        purchasePrice: Decimal(100),
        currentPrice: Decimal(12),
        currencyCode: "USD"
    )

    let totals = PortfolioTotals(
        positions: [positionWithoutExchangeRate],
        cash: Cash(available: Decimal(960), deposited: Decimal(4_500))
    )

    #expect(totals.investedInEUR == Decimal(4_500))
    #expect(totals.cashInEUR == Decimal(960))
    #expect(totals.valueInEUR == nil)
}

@Test func totalsKeepTheDepositsWhenTheCashIsUnknown() throws {
    let totals = PortfolioTotals(
        positions: [],
        cash: Cash(available: nil, deposited: Decimal(1_000))
    )

    #expect(totals.investedInEUR == Decimal(1_000))
    #expect(totals.cashInEUR == nil)
    #expect(totals.valueInEUR == nil)
}

@MainActor
@Test func headerTotalsAreUnknownUntilThePortfolioLoads() {
    let model = PortfolioMother.model()

    #expect(model.totals == nil)
}

@MainActor
@Test func headerTotalsFollowTheDepositsTheCashAndThePositionsValue() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))

    let totals = try #require(model.totals)
    let cashInEUR = try #require(totals.cashInEUR)
    let investedInEUR = model.positions.compactMap(\.investedInEUR).reduce(Decimal.zero, +)
    let positionsValueInEUR = model.positions.compactMap(\.positionValueInEUR).reduce(Decimal.zero, +)

    #expect(totals.investedInEUR == Decimal(13_000))
    #expect(cashInEUR == Decimal(13_000) - investedInEUR)
    #expect(totals.valueInEUR == positionsValueInEUR + cashInEUR)
}

@MainActor
@Test func headerTotalsGrowWithEveryIncome() async throws {
    let model = PortfolioMother.model()

    try await model.addDeposit(PortfolioMother.deposit(Decimal(3_000)))
    try await model.addDeposit(PortfolioMother.deposit(Decimal(500)))

    #expect(model.totals?.investedInEUR == Decimal(13_500))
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
        stock: Stock(ticker: "AAPL", name: "AAPL"),
        quantity: quantity,
        purchasePrice: purchasePrice,
        currentPrice: currentPrice,
        currencyCode: currencyCode,
        exchangeRateToEUR: exchangeRate
    )
}
