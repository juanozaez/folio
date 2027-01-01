import AppKit
import Portfolio
import Position
import SwiftUI
import Transaction

@main
struct FolioApp: App {
    @NSApplicationDelegateAdaptor(AppActivation.self) private var activation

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

@MainActor
final class AppActivation: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        _ = NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }
}
