import Foundation
import Testing
@testable import CashDeposit

@Test func inMemoryCashDepositRepositoryStartsWithTheSampleIncome() async throws {
    let repository = InMemoryCashDepositRepository()

    let deposits = try await repository.search()

    #expect(deposits.map(\.amount) == [Decimal(10_000)])
}

@Test func inMemoryCashDepositRepositoryReturnsCreatedDepositsAfterTheSampleIncome() async throws {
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

    try await repository.create(first)
    try await repository.create(second)

    let deposits = try await repository.search()
    #expect(deposits.count == 3)
    #expect(Array(deposits.suffix(2)) == [first, second])
}

@Test func inMemoryCashDepositRepositoryKeepsEachInstanceDepositsSeparate() async throws {
    let repository = InMemoryCashDepositRepository()
    let otherRepository = InMemoryCashDepositRepository()
    let deposit = try CashDepositMother.make()

    try await repository.create(deposit)

    let otherDeposits = try await otherRepository.search()
    #expect(!otherDeposits.contains(deposit))
}
