import Foundation
import Testing
@testable import Cash

@Test func inMemoryCashDepositRepositoryStartsEmpty() async throws {
    let repository = InMemoryCashDepositRepository()

    let deposits = try await repository.loadCashDeposits()

    #expect(deposits.isEmpty)
}

@Test func inMemoryCashDepositRepositoryReturnsAddedDepositsInInsertionOrder() async throws {
    let repository = InMemoryCashDepositRepository()
    let first = try CashDepositMother.make(
        id: CashDepositID(rawValue: UUID(uuidString: "00000000-0000-0000-0000-000000000501")!),
        date: Date(timeIntervalSince1970: 1),
        amount: Decimal(500)
    )
    let second = try CashDepositMother.make(
        id: CashDepositID(rawValue: UUID(uuidString: "00000000-0000-0000-0000-000000000502")!),
        date: Date(timeIntervalSince1970: 2),
        amount: Decimal(string: "250.75")!
    )

    try await repository.add(first)
    try await repository.add(second)

    let deposits = try await repository.loadCashDeposits()
    #expect(deposits == [first, second])
}

@Test func inMemoryCashDepositRepositoryKeepsEachInstanceDepositsSeparate() async throws {
    let repository = InMemoryCashDepositRepository()
    let otherRepository = InMemoryCashDepositRepository()
    let deposit = try CashDepositMother.make()

    try await repository.add(deposit)

    let otherDeposits = try await otherRepository.loadCashDeposits()
    #expect(otherDeposits.isEmpty)
}
