public struct SearchTransactions: Sendable {
    private let repository: any TransactionRepository

    public init(repository: any TransactionRepository) {
        self.repository = repository
    }

    public func execute() async throws -> [Transaction] {
        try await repository.loadTransactions()
    }
}
