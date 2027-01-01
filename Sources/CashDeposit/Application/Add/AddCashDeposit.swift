import Foundation

public struct AddCashDeposit: Sendable {
    private let repository: any CashDepositRepository

    public init(repository: any CashDepositRepository) {
        self.repository = repository
    }

    public func execute(
        id: CashDepositID = CashDepositID(rawValue: UUID()),
        date: Date,
        amount: Decimal
    ) async throws {
        let deposit = try CashDeposit(id: id, date: date, amount: amount)
        try await repository.create(deposit)
    }
}
