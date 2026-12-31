import Position
import SwiftUI
import Transaction

@main
struct FolioApp: App {
    private let addTransaction: AddTransaction
    private let searchPositions: SearchPositions

    init() {
        let repository = InMemoryTransactionRepository()
        let searchTransactions = SearchTransactions(repository: repository)
        addTransaction = AddTransaction(repository: repository)
        searchPositions = SearchPositions(searchTransactions: searchTransactions)
    }

    var body: some Scene {
        WindowGroup {
            PortfolioView(loadPositions: searchPositions, addTransaction: addTransaction)
        }
    }
}
