public protocol TransactionRepository: Sendable {
    func loadTransactions() async throws -> [Transaction]
    func add(_ transaction: Transaction) async throws
}
