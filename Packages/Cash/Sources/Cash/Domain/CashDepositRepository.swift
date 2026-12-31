public protocol CashDepositRepository: Sendable {
    func loadCashDeposits() async throws -> [CashDeposit]
    func add(_ deposit: CashDeposit) async throws
}
