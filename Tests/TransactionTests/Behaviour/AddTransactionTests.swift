import Foundation
import Testing
@testable import Transaction

@Test func addTransactionStoresTheOperationPassedByCaller() async throws {
    let repository = RecordingTransactionRepository()
    let useCase = AddTransaction(repository: repository)

    for operation in [TransactionOperation.buy, .sell] {
        try await useCase.execute(
            type: operation,
            ticker: "AAPL",
            date: Date(timeIntervalSince1970: 0),
            quantity: Decimal(2),
            price: Decimal(150),
            currencyCode: "USD"
        )
    }

    let saved = await repository.savedTransactions
    #expect(saved.map(\.operation) == [.buy, .sell])
}

@Test func addTransactionDoesNotSaveInvalidTransaction() async throws {
    let repository = RecordingTransactionRepository()
    let useCase = AddTransaction(repository: repository)

    do {
        try await useCase.execute(
            type: .buy,
            ticker: "   ",
            date: Date(timeIntervalSince1970: 0),
            quantity: Decimal(2),
            price: Decimal(150),
            currencyCode: "USD"
        )
        Issue.record("Expected invalid ticker to be rejected")
    } catch let error as TransactionError {
        #expect(error == .tickerMustNotBeEmpty)
    } catch {
        Issue.record("Unexpected error: \(error)")
    }

    let saved = await repository.savedTransactions
    #expect(saved.isEmpty)
}

@Test func addTransactionPropagatesRepositoryErrors() async throws {
    let repository = RecordingTransactionRepository(addError: .unavailable)
    let useCase = AddTransaction(repository: repository)

    do {
        try await useCase.execute(
            type: .sell,
            ticker: "AAPL",
            date: Date(timeIntervalSince1970: 0),
            quantity: Decimal(1),
            price: Decimal(150),
            currencyCode: "USD"
        )
        Issue.record("Expected repository error to propagate")
    } catch let error as RepositoryError {
        #expect(error == .unavailable)
    } catch {
        Issue.record("Unexpected error: \(error)")
    }
}

private actor RecordingTransactionRepository: TransactionRepository {
    private(set) var savedTransactions: [Transaction] = []
    private let addError: RepositoryError?

    init(addError: RepositoryError? = nil) {
        self.addError = addError
    }

    func loadTransactions() async throws -> [Transaction] {
        savedTransactions
    }

    func add(_ transaction: Transaction) async throws {
        if let addError {
            throw addError
        }
        savedTransactions.append(transaction)
    }
}

private enum RepositoryError: Error, Equatable {
    case unavailable
}
