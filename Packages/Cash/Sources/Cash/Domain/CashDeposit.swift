import Foundation

public struct CashDepositID: Hashable, Sendable {
    public let rawValue: UUID

    public init(rawValue: UUID) {
        self.rawValue = rawValue
    }
}

public enum CashDepositError: Error, Equatable, Sendable {
    case amountMustBePositive
}

public struct CashDeposit: Identifiable, Equatable, Sendable {
    public let id: CashDepositID
    public let date: Date
    public let amount: Decimal

    public init(id: CashDepositID, date: Date, amount: Decimal) throws {
        guard amount > .zero else {
            throw CashDepositError.amountMustBePositive
        }

        self.id = id
        self.date = date
        self.amount = amount
    }
}
