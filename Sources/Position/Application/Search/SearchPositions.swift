import ExchangeRates
import Foundation
import Stock
import Transaction

public struct SearchPositions: Sendable {
    private let searchTransactions: SearchTransactions
    private let stocks: any StockProvider
    private let exchangeRatesToEUR: ExchangeRatesToEUR

    public init(
        searchTransactions: SearchTransactions,
        stocks: any StockProvider,
        exchangeRates: any ExchangeRateProvider
    ) {
        self.searchTransactions = searchTransactions
        self.stocks = stocks
        self.exchangeRatesToEUR = ExchangeRatesToEUR(provider: exchangeRates)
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
        guard !groupOrder.isEmpty else {
            return []
        }

        let stocks = try await resolveStocks(forTickers: groupOrder.map(\.ticker))
        let rates = try await exchangeRatesToEUR.rates(for: groupOrder.map(\.currencyCode))

        return try groupOrder.map { key in
            let stock = try stocks[key.ticker] ?? Stock(ticker: key.ticker, name: key.ticker)
            return try Position.fromBuyTransactions(
                groups[key] ?? [],
                stock: stock,
                currentPrice: marketPrice(for: key, of: stock),
                exchangeRateToEUR: rates[CurrencyCode.normalized(key.currencyCode)]
            )
        }
    }

    private func marketPrice(for key: PositionKey, of stock: Stock) -> Decimal? {
        guard
            let price = stock.price,
            CurrencyCode.normalized(price.currencyCode) == CurrencyCode.normalized(key.currencyCode)
        else {
            return nil
        }
        return price.price
    }

    private func resolveStocks(forTickers tickers: [String]) async throws -> [String: Stock] {
        let stocks = self.stocks
        return try await withThrowingTaskGroup(of: (String, Stock?).self) { group in
            for ticker in Set(tickers) {
                group.addTask {
                    do {
                        return (ticker, try await stocks.stock(forTicker: ticker))
                    } catch {
                        try Task.checkCancellation()
                        return (ticker, nil)
                    }
                }
            }

            var resolved: [String: Stock] = [:]
            for try await (ticker, stock) in group {
                if let stock {
                    resolved[ticker] = stock
                }
            }
            return resolved
        }
    }
}

private struct PositionKey: Hashable {
    let ticker: String
    let currencyCode: String
}
