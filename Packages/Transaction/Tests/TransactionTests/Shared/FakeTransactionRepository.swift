import Transaction

public actor FakeTransactionRepository: TransactionRepository {
    public private(set) var savedTransactions: [Transaction] = []
    private let transactions: [Transaction]

    public init(transactions: [Transaction] = []) {
        self.transactions = transactions
    }

    public func loadTransactions() async throws -> [Transaction] {
        transactions + savedTransactions
    }

    public func add(_ transaction: Transaction) async throws {
        savedTransactions.append(transaction)
    }
}
