import CashDeposit
import Foundation
import Position

struct PortfolioTotals: Equatable, Sendable {
    let investedInEUR: Decimal?
    let cashInEUR: Decimal
    let valueInEUR: Decimal?

    init(positions: [Position], cash: Cash) {
        self.investedInEUR = Self.total(of: positions.map(\.investedInEUR))
        self.cashInEUR = cash.available
        self.valueInEUR = Self.total(of: positions.map(\.positionValueInEUR))
    }

    private static func total(of amountsInEUR: [Decimal?]) -> Decimal? {
        guard amountsInEUR.allSatisfy({ $0 != nil }) else {
            return nil
        }
        return amountsInEUR.compactMap { $0 }.reduce(Decimal.zero, +)
    }
}
