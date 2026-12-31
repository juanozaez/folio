import Foundation
import Testing
@testable import Transaction
import TransactionTestSupport

@Test func searchTransactionsReturnsTransactionsProvidedByItsPort() async throws {
    let expected = [
        try TransactionMother.make(
            id: TransactionID(rawValue: UUID(uuidString: "00000000-0000-0000-0000-000000000201")!),
            operation: .buy,
            ticker: "AAPL",
            date: Date(timeIntervalSince1970: 0),
            quantity: Decimal(2),
            price: Decimal(150),
            currencyCode: "USD"
        )
    ]
    let useCase = SearchTransactions(repository: StubTransactionRepository(transactions: expected))

    let actual = try await useCase.execute()

    #expect(actual == expected)
}

private struct StubTransactionRepository: TransactionRepository {
    let transactions: [Transaction]

    func loadTransactions() async throws -> [Transaction] {
        transactions
    }

    func add(_ transaction: Transaction) async throws {}
}
