import Position
import SwiftUI
import Transaction

@main
struct FolioApp: App {
    var body: some Scene {
        WindowGroup {
            let searchTransactions = SearchTransactions(repository: InMemoryTransactionRepository())
            PortfolioView(loadPositions: SearchPositions(searchTransactions: searchTransactions))
        }
    }
}
