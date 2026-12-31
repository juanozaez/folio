public actor InMemoryCashDepositRepository: CashDepositRepository {
    private var deposits: [CashDeposit] = []

    public init() {}

    public func loadCashDeposits() async throws -> [CashDeposit] {
        deposits
    }

    public func add(_ deposit: CashDeposit) async throws {
        deposits.append(deposit)
    }
}
