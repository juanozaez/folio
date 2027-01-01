import Foundation

struct Performance: Equatable, Sendable {
    let amount: Decimal
    let percentage: Decimal

    var isGain: Bool {
        amount >= .zero
    }

    static func between(invested: Decimal?, value: Decimal?) -> Performance? {
        guard let invested, let value, invested > .zero else {
            return nil
        }
        let amount = value - invested
        return Performance(amount: amount, percentage: amount / invested * 100)
    }
}
