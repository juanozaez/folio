import Foundation
import CashDeposit

enum CashDepositMother {
    static func make(
        id: CashDepositID = CashDepositID(rawValue: UUID()),
        date: Date = Date(timeIntervalSince1970: 1_767_225_600),
        amount: Decimal = Decimal(1_000)
    ) throws -> CashDeposit {
        try CashDeposit(id: id, date: date, amount: amount)
    }
}
