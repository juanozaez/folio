import Foundation

public actor InMemoryMarketPriceProvider: MarketPriceProvider {
    private let prices: [String: MarketPrice]

    public init() {
        do {
            prices = try Self.samplePrices()
        } catch {
            preconditionFailure("Invalid value in the fixed sample market price fixture")
        }
    }

    public func currentPrice(forTicker ticker: String) async throws -> MarketPrice {
        guard let price = prices[ticker] else {
            throw MarketPriceError.priceNotAvailable(ticker: ticker)
        }
        return price
    }

    private static func samplePrices() throws -> [String: MarketPrice] {
        try [
            "AAPL": MarketPrice(price: decimal("232.50"), currencyCode: "USD"),
            "MSFT": MarketPrice(price: decimal("415.00"), currencyCode: "USD"),
            "NVDA": MarketPrice(price: decimal("121.75"), currencyCode: "USD"),
            "ASML": MarketPrice(price: decimal("640.00"), currencyCode: "EUR"),
        ]
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in the fixed sample market price fixture: \(value)")
    }
    return amount
}
