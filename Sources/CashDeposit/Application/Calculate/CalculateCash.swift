import ExchangeRates
import Foundation
import Transaction

public struct CalculateCash: Sendable {
    private let depositRepository: any CashDepositRepository
    private let searchTransactions: SearchTransactions
    private let exchangeRatesToEUR: ExchangeRatesToEUR

    public init(
        depositRepository: any CashDepositRepository,
        searchTransactions: SearchTransactions,
        exchangeRates: any ExchangeRateProvider
    ) {
        self.depositRepository = depositRepository
        self.searchTransactions = searchTransactions
        self.exchangeRatesToEUR = ExchangeRatesToEUR(provider: exchangeRates)
    }

    public func execute() async throws -> Cash {
        let deposits = try await depositRepository.search()
        let transactions = try await searchTransactions.execute()

        let deposited = deposits.reduce(Decimal.zero) { $0 + $1.amount }
        let spent = try await spentInEUR(transactions.filter { $0.operation == .buy })

        return Cash(available: spent.map { deposited - $0 }, deposited: deposited)
    }

    private func spentInEUR(_ buys: [Transaction]) async throws -> Decimal? {
        let rates = try await exchangeRatesToEUR.rates(for: buys.map(\.currencyCode))
        var spent = Decimal.zero

        for buy in buys {
            let currency = CurrencyCode.normalized(buy.currencyCode)
            if currency == Cash.currencyCode {
                spent += buy.totalAmount
            } else if let rate = rates[currency] {
                spent += rate.convert(buy.totalAmount)
            } else {
                return nil
            }
        }
        return spent
    }
}
