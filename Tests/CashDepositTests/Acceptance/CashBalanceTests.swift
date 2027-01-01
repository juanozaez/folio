import Foundation
import Testing
import CashDeposit
import Transaction

@Test func recordedDepositsAndEuroPurchasesUpdateAvailableCash() async throws {
    let depositRepository = InMemoryCashDepositRepository()
    let transactionRepository = InMemoryTransactionRepository()
    let addCashDeposit = AddCashDeposit(repository: depositRepository)
    let addTransaction = AddTransaction(repository: transactionRepository)
    let calculateCash = CalculateCash(
        depositRepository: depositRepository,
        searchTransactions: SearchTransactions(repository: transactionRepository)
    )

    try await addCashDeposit.execute(
        date: Date(timeIntervalSince1970: 1_767_225_600),
        amount: Decimal(5_000)
    )
    try await addTransaction.execute(
        type: .buy,
        ticker: "ASML",
        date: Date(timeIntervalSince1970: 1_767_225_600),
        quantity: Decimal(1),
        price: Decimal(1_000),
        currencyCode: "EUR"
    )

    let cash = try await calculateCash.execute()

    #expect(cash.available == Decimal(11_960))
}

@Test func cashStartsWithTheSampleIncomeAndSubtractsEuroPurchases() async throws {
    let depositRepository = InMemoryCashDepositRepository()
    let transactionRepository = InMemoryTransactionRepository()
    let calculateCash = CalculateCash(
        depositRepository: depositRepository,
        searchTransactions: SearchTransactions(repository: transactionRepository)
    )

    let cash = try await calculateCash.execute()

    #expect(cash.available == Decimal(7_960))
}
