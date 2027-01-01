import CashDeposit

public struct FakeCashDepositRepository: CashDepositRepository {
    public let deposits: [CashDeposit]

    public init(deposits: [CashDeposit]) {
        self.deposits = deposits
    }

    public func search() async throws -> [CashDeposit] {
        deposits
    }

    public func create(_ deposit: CashDeposit) async throws {}
}
