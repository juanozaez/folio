import CashDeposit

struct StubCashDepositRepository: CashDepositRepository {
    let deposits: [CashDeposit]

    func search() async throws -> [CashDeposit] {
        deposits
    }

    func create(_ deposit: CashDeposit) async throws {}
}
