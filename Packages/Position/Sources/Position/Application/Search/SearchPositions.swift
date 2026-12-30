import Transaction

/// Builds the portfolio positions from transactions returned by `SearchTransactions`.
public struct SearchPositions: Sendable {
    private let searchTransactions: SearchTransactions

    public init(searchTransactions: SearchTransactions) {
        self.searchTransactions = searchTransactions
    }

    public func execute() async throws -> [Position] {
        let transactions = try await searchTransactions.execute()
        var groups: [PositionKey: [Transaction]] = [:]
        var groupOrder: [PositionKey] = []

        for transaction in transactions where transaction.operation == .buy {
            let key = PositionKey(ticker: transaction.ticker, currencyCode: transaction.currencyCode)
            if groups[key] == nil {
                groupOrder.append(key)
                groups[key] = []
            }
            groups[key, default: []].append(transaction)
        }

        return try groupOrder.map { key in
            try Position.fromBuyTransactions(groups[key] ?? [])
        }
    }
}

private struct PositionKey: Hashable {
    let ticker: String
    let currencyCode: String
}
