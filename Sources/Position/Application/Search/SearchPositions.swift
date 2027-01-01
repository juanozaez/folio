import ExchangeRates
import Foundation
import StockPrices
import Transaction

public struct SearchPositions: Sendable {
    private let searchTransactions: SearchTransactions
    private let stockPrices: any StockPriceProvider
    private let exchangeRatesToEUR: ExchangeRatesToEUR

    public init(
        searchTransactions: SearchTransactions,
        stockPrices: any StockPriceProvider,
        exchangeRates: any ExchangeRateProvider
    ) {
        self.searchTransactions = searchTransactions
        self.stockPrices = stockPrices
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

        let quotes = try await quotes(forTickers: groupOrder.map(\.ticker))
        let rates = try await exchangeRatesToEUR.rates(for: groupOrder.map(\.currencyCode))

        return try groupOrder.map { key in
            try Position.fromBuyTransactions(
                groups[key] ?? [],
                currentPrice: marketPrice(for: key, in: quotes),
                exchangeRateToEUR: rates[CurrencyCode.normalized(key.currencyCode)]
            )
        }
    }

    private func marketPrice(for key: PositionKey, in quotes: [String: StockPrice]) -> Decimal? {
        guard
            let quote = quotes[key.ticker],
            CurrencyCode.normalized(quote.currencyCode) == CurrencyCode.normalized(key.currencyCode)
        else {
            return nil
        }
        return quote.price
    }

    private func quotes(forTickers tickers: [String]) async throws -> [String: StockPrice] {
        let stockPrices = self.stockPrices
        return try await withThrowingTaskGroup(of: (String, StockPrice?).self) { group in
            for ticker in Set(tickers) {
                group.addTask {
                    do {
                        return (ticker, try await stockPrices.currentPrice(forTicker: ticker))
                    } catch {
                        try Task.checkCancellation()
                        return (ticker, nil)
                    }
                }
            }

            var quotes: [String: StockPrice] = [:]
            for try await (ticker, quote) in group {
                if let quote {
                    quotes[ticker] = quote
                }
            }
            return quotes
        }
    }
}

private struct PositionKey: Hashable {
    let ticker: String
    let currencyCode: String
}
