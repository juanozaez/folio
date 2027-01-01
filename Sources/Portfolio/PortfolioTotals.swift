import CashDeposit
import Foundation
import Position

struct PortfolioTotals: Equatable, Sendable {
    let investedInEUR: Decimal
    let cashInEUR: Decimal?
    let valueInEUR: Decimal?

    var performance: Performance? {
        Performance.between(invested: investedInEUR, value: valueInEUR)
    }

    init(positions: [Position], cash: Cash) {
        self.investedInEUR = cash.deposited
        self.cashInEUR = cash.available
        self.valueInEUR = Self.value(of: positions, plus: cash.available)
    }

    private static func value(of positions: [Position], plus cashInEUR: Decimal?) -> Decimal? {
        let valueInEUR = positions.map(\.positionValueInEUR)
        guard let cashInEUR, valueInEUR.allSatisfy({ $0 != nil }) else {
            return nil
        }
        return valueInEUR.compactMap { $0 }.reduce(cashInEUR, +)
    }
}
