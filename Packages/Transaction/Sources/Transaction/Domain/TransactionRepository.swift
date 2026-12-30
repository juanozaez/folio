/// Reads recorded transactions without exposing storage details.
public protocol TransactionRepository: Sendable {
    func loadTransactions() async throws -> [Transaction]
}
