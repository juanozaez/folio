import Foundation
import Testing
@testable import CashDeposit

@Test func addCashDepositStoresTheDepositPassedByCaller() async throws {
    let repository = RecordingCashDepositRepository()
    let useCase = AddCashDeposit(repository: repository)
    let date = Date(timeIntervalSince1970: 1_767_225_600)
    let id = CashDepositID(rawValue: UUID(uuidString: "00000000-0000-0000-0000-000000000601")!)

    try await useCase.execute(id: id, date: date, amount: Decimal(string: "1500.50")!)

    let saved = await repository.savedDeposits
    #expect(saved.count == 1)
    #expect(saved.first?.id == id)
    #expect(saved.first?.date == date)
    #expect(saved.first?.amount == Decimal(string: "1500.50")!)
}

@Test func addCashDepositDoesNotStoreNonPositiveAmount() async throws {
    let repository = RecordingCashDepositRepository()
    let useCase = AddCashDeposit(repository: repository)

    for amount in [Decimal.zero, Decimal(-0.01)] {
        do {
            try await useCase.execute(date: Date(timeIntervalSince1970: 1), amount: amount)
            Issue.record("Expected amount \(amount) to be rejected")
        } catch let error as CashDepositError {
            #expect(error == .amountMustBePositive)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    let saved = await repository.savedDeposits
    #expect(saved.isEmpty)
}

@Test func addCashDepositPropagatesRepositoryErrors() async throws {
    let repository = RecordingCashDepositRepository(createError: .unavailable)
    let useCase = AddCashDeposit(repository: repository)

    do {
        try await useCase.execute(date: Date(timeIntervalSince1970: 1), amount: Decimal(100))
        Issue.record("Expected repository error to propagate")
    } catch let error as RepositoryError {
        #expect(error == .unavailable)
    } catch {
        Issue.record("Unexpected error: \(error)")
    }

    let saved = await repository.savedDeposits
    #expect(saved.isEmpty)
}

private actor RecordingCashDepositRepository: CashDepositRepository {
    private(set) var savedDeposits: [CashDeposit] = []
    private let createError: RepositoryError?

    init(createError: RepositoryError? = nil) {
        self.createError = createError
    }

    func search() async throws -> [CashDeposit] {
        savedDeposits
    }

    func create(_ deposit: CashDeposit) async throws {
        if let createError {
            throw createError
        }
        savedDeposits.append(deposit)
    }
}

private enum RepositoryError: Error, Equatable {
    case unavailable
}
