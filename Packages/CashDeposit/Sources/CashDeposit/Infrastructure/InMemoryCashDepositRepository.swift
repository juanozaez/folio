public actor InMemoryCashDepositRepository: CashDepositRepository {
    private var deposits: [CashDeposit] = []

    public init() {}

    public func search() async throws -> [CashDeposit] {
        deposits
    }

    public func create(_ deposit: CashDeposit) async throws {
        deposits.append(deposit)
    }
}
