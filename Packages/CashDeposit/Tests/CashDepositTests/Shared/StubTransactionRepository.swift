import Transaction

struct StubTransactionRepository: TransactionRepository {
    let transactions: [Transaction]

    func loadTransactions() async throws -> [Transaction] {
        transactions
    }

    func add(_ transaction: Transaction) async throws {}
}
