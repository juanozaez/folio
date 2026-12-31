public protocol CashDepositRepository: Sendable {
    func search() async throws -> [CashDeposit]
    func create(_ deposit: CashDeposit) async throws
}
