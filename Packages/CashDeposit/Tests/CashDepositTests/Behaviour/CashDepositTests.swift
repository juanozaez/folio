import Foundation
import Testing
@testable import CashDeposit

struct CashDepositTests {
    private let fixedDate = Date(timeIntervalSince1970: 1_767_225_600)
    private let fixedID = CashDepositID(
        rawValue: UUID(uuidString: "00000000-0000-0000-0000-000000000401")!
    )

    @Test("Keeps the identity, date and amount of the deposit")
    func keepsIdentityDateAndAmount() throws {
        let deposit = try CashDeposit(
            id: fixedID,
            date: fixedDate,
            amount: Decimal(string: "1234.56")!
        )

        #expect(deposit.id == fixedID)
        #expect(deposit.date == fixedDate)
        #expect(deposit.amount == Decimal(string: "1234.56")!)
    }

    @Test("Accepts the smallest positive amount")
    func acceptsSmallestPositiveAmount() throws {
        let deposit = try CashDeposit(
            id: fixedID,
            date: fixedDate,
            amount: Decimal(string: "0.01")!
        )

        #expect(deposit.amount == Decimal(string: "0.01")!)
    }

    @Test("Rejects zero amount")
    func rejectsZeroAmount() {
        #expect(throws: CashDepositError.amountMustBePositive) {
            try CashDeposit(id: fixedID, date: fixedDate, amount: .zero)
        }
    }

    @Test("Rejects negative amount")
    func rejectsNegativeAmount() {
        #expect(throws: CashDepositError.amountMustBePositive) {
            try CashDeposit(id: fixedID, date: fixedDate, amount: Decimal(-0.01))
        }
    }
}
