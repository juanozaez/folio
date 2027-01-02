import CashDeposit
import ExchangeRates
import Foundation
import NewCashDeposit
@testable import Portfolio
import Position
import Stock
import Transaction

@MainActor
enum PortfolioMother {
    static func model() -> PortfolioPresentationModel {
        let depositRepository = InMemoryCashDepositRepository()
        let transactionRepository = InMemoryTransactionRepository()
        let searchTransactions = SearchTransactions(repository: transactionRepository)
        let exchangeRates = InMemoryExchangeRateProvider()

        return PortfolioPresentationModel(
            loadPositions: SearchPositions(
                searchTransactions: searchTransactions,
                stockPrices: InMemoryStockPriceProvider(),
                exchangeRates: exchangeRates
            ),
            addTransaction: AddTransaction(repository: transactionRepository),
            calculateCash: CalculateCash(
                depositRepository: depositRepository,
                searchTransactions: searchTransactions,
                exchangeRates: exchangeRates
            ),
            addCashDeposit: AddCashDeposit(repository: depositRepository),
            stocks: InMemoryStockCatalog()
        )
    }

    static func deposit(_ amount: Decimal) -> NewCashDepositInput {
        NewCashDepositInput(date: Date(timeIntervalSince1970: 1_767_225_600), amount: amount)
    }
}
