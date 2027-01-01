import Foundation
import Market

struct YahooChartQuote: Decodable {
    struct Chart: Decodable {
        let result: [Listing]?
    }

    struct Listing: Decodable {
        let meta: Meta?
        let indicators: Indicators?

        var quotedCurrency: String? {
            guard let currency = meta?.currency?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !currency.isEmpty
            else {
                return nil
            }
            return currency
        }

        var quotedPrice: Decimal? {
            if let marketPrice = meta?.regularMarketPrice, marketPrice > .zero {
                return marketPrice
            }
            guard let lastClose = indicators?.quote?.first?.close?.compactMap({ $0 }).last,
                  lastClose > .zero
            else {
                return nil
            }
            return lastClose
        }
    }

    struct Meta: Decodable {
        let currency: String?
        let regularMarketPrice: Decimal?
    }

    struct Indicators: Decodable {
        let quote: [Series]?
    }

    struct Series: Decodable {
        let close: [Decimal?]?
    }

    let chart: Chart

    static func marketPrice(from data: Data, ticker: String) throws -> MarketPrice {
        let quote: YahooChartQuote
        do {
            quote = try JSONDecoder().decode(YahooChartQuote.self, from: data)
        } catch {
            throw MarketPriceError.providerUnavailable(ticker: ticker)
        }

        guard let listing = quote.chart.result?.first else {
            throw MarketPriceError.priceNotAvailable(ticker: ticker)
        }
        guard let currency = listing.quotedCurrency else {
            throw MarketPriceError.providerUnavailable(ticker: ticker)
        }
        guard let price = listing.quotedPrice else {
            throw MarketPriceError.priceNotAvailable(ticker: ticker)
        }
        return try MarketPrice(price: price, currencyCode: currency)
    }
}
