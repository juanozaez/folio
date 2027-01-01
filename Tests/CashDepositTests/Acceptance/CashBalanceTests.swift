import CashDeposit
import ExchangeRates
import Foundation
import Testing
import Transaction

@Test func recordedDepositsAndPurchasesUpdateTheAvailableCash() async throws {
    let depositRepository = InMemoryCashDepositRepository()
    let transactionRepository = InMemoryTransactionRepository()
    let addCashDeposit = AddCashDeposit(repository: depositRepository)
    let addTransaction = AddTransaction(repository: transactionRepository)
    let calculateCash = CalculateCash(
        depositRepository: depositRepository,
        searchTransactions: SearchTransactions(repository: transactionRepository),
        exchangeRates: InMemoryExchangeRateProvider()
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

    #expect(cash.deposited == Decimal(15_000))
    #expect(roundedToCents(cash.available) == Decimal(string: "6971.81"))
}

@Test func cashStartsWithTheSampleIncomeAndSubtractsEveryPurchase() async throws {
    let depositRepository = InMemoryCashDepositRepository()
    let transactionRepository = InMemoryTransactionRepository()
    let calculateCash = CalculateCash(
        depositRepository: depositRepository,
        searchTransactions: SearchTransactions(repository: transactionRepository),
        exchangeRates: InMemoryExchangeRateProvider()
    )

    let cash = try await calculateCash.execute()

    #expect(cash.deposited == Decimal(10_000))
    #expect(roundedToCents(cash.available) == Decimal(string: "2971.81"))
}

private func roundedToCents(_ amount: Decimal?) -> Decimal? {
    guard var value = amount else {
        return nil
    }
    var rounded = Decimal()
    NSDecimalRound(&rounded, &value, 2, .plain)
    return rounded
}
