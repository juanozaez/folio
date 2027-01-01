import CashDeposit

struct FakeCashDepositRepository: CashDepositRepository {
    let deposits: [CashDeposit]

    func search() async throws -> [CashDeposit] {
        deposits
    }

    func create(_ deposit: CashDeposit) async throws {}
}
