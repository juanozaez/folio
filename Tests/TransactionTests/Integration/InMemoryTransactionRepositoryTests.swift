import Foundation
import Testing
@testable import Transaction

@Test func inMemoryTransactionRepositoryReturnsAddedTransaction() async throws {
    let repository = InMemoryTransactionRepository()
    let added = try Transaction(
        id: TransactionID(rawValue: UUID(uuidString: "00000000-0000-0000-0000-000000000301")!),
        operation: .sell,
        ticker: "AAPL",
        date: Date(timeIntervalSince1970: 1),
        quantity: Decimal(1),
        price: Decimal(150),
        currencyCode: "USD"
    )

    try await repository.add(added)

    let transactions = try await repository.loadTransactions()
    #expect(transactions.last == added)
}
