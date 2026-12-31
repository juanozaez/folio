import Foundation
import Testing
@testable import CashDeposit
import Transaction
import TransactionTestSupport

@Test func cashEqualsDepositsWhenThereAreNoPurchases() async throws {
    let deposits = [
        try CashDepositMother.make(amount: Decimal(500)),
        try CashDepositMother.make(amount: Decimal(string: "250.75")!),
    ]
    let useCase = CalculateCash(
        depositRepository: StubCashDepositRepository(deposits: deposits),
        searchTransactions: SearchTransactions(repository: StubTransactionRepository(transactions: []))
    )

    let cash = try await useCase.execute()

    #expect(cash == Cash(available: Decimal(string: "750.75")!))
}

@Test func cashSubtractsEuroPurchasesFromDeposits() async throws {
    let deposits = [try CashDepositMother.make(amount: Decimal(5_000))]
    let purchases = try TransactionMother.asmlBuysAtDifferentPrices()
    let useCase = CalculateCash(
        depositRepository: StubCashDepositRepository(deposits: deposits),
        searchTransactions: SearchTransactions(repository: StubTransactionRepository(transactions: purchases))
    )

    let cash = try await useCase.execute()

    #expect(cash.available == Decimal(1_700))
}

@Test func cashIgnoresPurchasesInOtherCurrencies() async throws {
    let deposits = [try CashDepositMother.make(amount: Decimal(5_000))]
    let transactions = [
        try TransactionMother.make(
            ticker: "ASML",
            quantity: Decimal(1),
            price: Decimal(1_000),
            currencyCode: "EUR"
        ),
        try TransactionMother.make(
            ticker: "AAPL",
            quantity: Decimal(10),
            price: Decimal(200),
            currencyCode: "USD"
        ),
    ]
    let useCase = CalculateCash(
        depositRepository: StubCashDepositRepository(deposits: deposits),
        searchTransactions: SearchTransactions(repository: StubTransactionRepository(transactions: transactions))
    )

    let cash = try await useCase.execute()

    #expect(cash.available == Decimal(4_000))
}

@Test func cashIgnoresSales() async throws {
    let deposits = [try CashDepositMother.make(amount: Decimal(1_000))]
    let sale = try TransactionMother.make(
        operation: .sell,
        ticker: "ASML",
        quantity: Decimal(1),
        price: Decimal(500),
        currencyCode: "EUR"
    )
    let useCase = CalculateCash(
        depositRepository: StubCashDepositRepository(deposits: deposits),
        searchTransactions: SearchTransactions(repository: StubTransactionRepository(transactions: [sale]))
    )

    let cash = try await useCase.execute()

    #expect(cash.available == Decimal(1_000))
}

@Test func cashCanBeNegativeWhenPurchasesExceedDeposits() async throws {
    let deposits = [try CashDepositMother.make(amount: Decimal(100))]
    let purchase = try TransactionMother.make(
        ticker: "ASML",
        quantity: Decimal(1),
        price: Decimal(250),
        currencyCode: "EUR"
    )
    let useCase = CalculateCash(
        depositRepository: StubCashDepositRepository(deposits: deposits),
        searchTransactions: SearchTransactions(repository: StubTransactionRepository(transactions: [purchase]))
    )

    let cash = try await useCase.execute()

    #expect(cash.available == Decimal(-150))
}
