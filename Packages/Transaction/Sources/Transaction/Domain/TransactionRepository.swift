/// Reads and records transactions without exposing storage details.
public protocol TransactionRepository: Sendable {
    func loadTransactions() async throws -> [Transaction]
    func add(_ transaction: Transaction) async throws
}
