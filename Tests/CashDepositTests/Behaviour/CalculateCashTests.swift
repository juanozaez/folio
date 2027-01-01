import CashDeposit
import ExchangeRatesTests
import Foundation
import Testing
import Transaction
import TransactionTests

@Test func cashEqualsTheDepositsWhenThereAreNoPurchases() async throws {
    let deposits = [
        try CashDepositMother.make(amount: Decimal(500)),
        try CashDepositMother.make(amount: Decimal(string: "250.75")!),
    ]
    let useCase = cashUseCase(deposits: deposits, transactions: [])

    let cash = try await useCase.execute()

    #expect(cash.deposited == Decimal(string: "750.75")!)
    #expect(cash.available == Decimal(string: "750.75")!)
}

@Test func cashSubtractsEuroPurchasesFromTheDeposits() async throws {
    let useCase = cashUseCase(
        deposits: [try CashDepositMother.make(amount: Decimal(5_000))],
        transactions: try TransactionMother.asmlBuysAtDifferentPrices()
    )

    let cash = try await useCase.execute()

    #expect(cash.available == Decimal(1_700))
}

@Test func cashSubtractsPurchasesInOtherCurrenciesConvertedToEUR() async throws {
    let useCase = cashUseCase(
        deposits: [try CashDepositMother.make(amount: Decimal(5_000))],
        transactions: [
            try TransactionMother.make(
                ticker: "AAPL",
                quantity: Decimal(10),
                price: Decimal(200),
                currencyCode: "USD"
            ),
            try TransactionMother.make(
                ticker: "ASML",
                quantity: Decimal(1),
                price: Decimal(1_000),
                currencyCode: "EUR"
            ),
        ],
        rates: [(base: "USD", quote: "EUR", rate: Decimal(string: "0.5")!)]
    )

    let cash = try await useCase.execute()

    #expect(cash.deposited == Decimal(5_000))
    #expect(cash.available == Decimal(3_000))
}

@Test func cashIsUnknownWhenAPurchaseCurrencyHasNoExchangeRate() async throws {
    let useCase = cashUseCase(
        deposits: [try CashDepositMother.make(amount: Decimal(1_000))],
        transactions: [
            try TransactionMother.make(
                ticker: "AAPL",
                quantity: Decimal(10),
                price: Decimal(200),
                currencyCode: "USD"
            )
        ]
    )

    let cash = try await useCase.execute()

    #expect(cash.deposited == Decimal(1_000))
    #expect(cash.available == nil)
}

@Test func cashIgnoresSales() async throws {
    let sale = try TransactionMother.make(
        operation: .sell,
        ticker: "ASML",
        quantity: Decimal(1),
        price: Decimal(500),
        currencyCode: "EUR"
    )
    let useCase = cashUseCase(
        deposits: [try CashDepositMother.make(amount: Decimal(1_000))],
        transactions: [sale]
    )

    let cash = try await useCase.execute()

    #expect(cash.available == Decimal(1_000))
}

@Test func cashCanBeNegativeWhenPurchasesExceedTheDeposits() async throws {
    let purchase = try TransactionMother.make(
        ticker: "ASML",
        quantity: Decimal(1),
        price: Decimal(250),
        currencyCode: "EUR"
    )
    let useCase = cashUseCase(
        deposits: [try CashDepositMother.make(amount: Decimal(100))],
        transactions: [purchase]
    )

    let cash = try await useCase.execute()

    #expect(cash.available == Decimal(-150))
}

private func cashUseCase(
    deposits: [CashDeposit],
    transactions: [Transaction],
    rates: [(base: String, quote: String, rate: Decimal)] = []
) -> CalculateCash {
    CalculateCash(
        depositRepository: FakeCashDepositRepository(deposits: deposits),
        searchTransactions: SearchTransactions(
            repository: FakeTransactionRepository(transactions: transactions)
        ),
        exchangeRates: FakeExchangeRateProvider(rates: rates)
    )
}
