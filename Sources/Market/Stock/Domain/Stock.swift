import Foundation

public struct Stock: Equatable, Sendable {
    public let ticker: String
    public let name: String
    public let logoURL: URL?
    public let price: StockPrice?

    public init(ticker: String, name: String, logoURL: URL? = nil, price: StockPrice? = nil) throws {
        let normalizedTicker = Self.normalizedTicker(ticker)
        guard !normalizedTicker.isEmpty else {
            throw StockError.tickerMustNotBeEmpty
        }
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedName.isEmpty else {
            throw StockError.nameMustNotBeEmpty
        }

        self.ticker = normalizedTicker
        self.name = normalizedName
        self.logoURL = logoURL
        self.price = price
    }

    static func normalizedTicker(_ ticker: String) -> String {
        ticker.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }
}

public enum StockError: Error, Equatable, Sendable {
    case tickerMustNotBeEmpty
    case nameMustNotBeEmpty
}
