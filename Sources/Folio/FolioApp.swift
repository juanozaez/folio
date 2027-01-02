import AppKit
import CashDeposit
import ExchangeRates
import Portfolio
import Position
import Stock
import SwiftUI
import Transaction

@main
struct FolioApp: App {
    @NSApplicationDelegateAdaptor(AppActivation.self) private var activation

    private let addTransaction: AddTransaction
    private let searchPositions: SearchPositions
    private let calculateCash: CalculateCash
    private let addCashDeposit: AddCashDeposit

    init() {
        let transactionRepository = InMemoryTransactionRepository()
        let cashDepositRepository = InMemoryCashDepositRepository()
        let searchTransactions = SearchTransactions(repository: transactionRepository)
        let exchangeRates = InMemoryExchangeRateProvider()
        addTransaction = AddTransaction(repository: transactionRepository)
        searchPositions = SearchPositions(
            searchTransactions: searchTransactions,
            stockPrices: InMemoryStockPriceProvider(),
            exchangeRates: exchangeRates
        )
        calculateCash = CalculateCash(
            depositRepository: cashDepositRepository,
            searchTransactions: searchTransactions,
            exchangeRates: exchangeRates
        )
        addCashDeposit = AddCashDeposit(repository: cashDepositRepository)
    }

    var body: some Scene {
        WindowGroup {
            PortfolioView(
                loadPositions: searchPositions,
                addTransaction: addTransaction,
                calculateCash: calculateCash,
                addCashDeposit: addCashDeposit,
                stocks: InMemoryStockCatalog()
            )
        }
    }
}

@MainActor
final class AppActivation: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        _ = NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }
}
