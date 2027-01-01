import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Market

struct YahooHTTPReply: Sendable {
    let statusCode: Int
    let body: Data
}

struct YahooMarketPriceProvider: MarketPriceProvider {
    private static let host = "query1.finance.yahoo.com"
    private static let userAgent = "Folio/1.0 (macOS)"

    private let transport: @Sendable (URL) async throws -> YahooHTTPReply

    init(session: URLSession = .shared) {
        transport = { url in
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.timeoutInterval = 10
            request.setValue(Self.userAgent, forHTTPHeaderField: "User-Agent")
            request.setValue("application/json", forHTTPHeaderField: "Accept")

            let (body, response) = try await session.data(for: request)
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            return YahooHTTPReply(statusCode: statusCode, body: body)
        }
    }

    init(transport: @escaping @Sendable (URL) async throws -> YahooHTTPReply) {
        self.transport = transport
    }

    func currentPrice(forTicker ticker: String) async throws -> MarketPrice {
        guard let symbol = YahooSymbol(ticker: ticker) else {
            throw MarketPriceError.priceNotAvailable(ticker: ticker)
        }
        let body = try await quoteBody(for: symbol, ticker: ticker)
        return try YahooChartQuote.marketPrice(from: body, ticker: ticker)
    }

    private func quoteBody(for symbol: YahooSymbol, ticker: String) async throws -> Data {
        guard let url = quoteURL(for: symbol) else {
            throw MarketPriceError.providerUnavailable(ticker: ticker)
        }

        let reply: YahooHTTPReply
        do {
            reply = try await transport(url)
        } catch {
            throw MarketPriceError.providerUnavailable(ticker: ticker)
        }

        switch reply.statusCode {
        case 200..<300:
            return reply.body
        case 404:
            throw MarketPriceError.priceNotAvailable(ticker: ticker)
        default:
            throw MarketPriceError.providerUnavailable(ticker: ticker)
        }
    }

    private func quoteURL(for symbol: YahooSymbol) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = Self.host
        components.path = "/v8/finance/chart/" + symbol.value
        components.queryItems = [
            URLQueryItem(name: "interval", value: "1d"),
            URLQueryItem(name: "range", value: "1d"),
        ]
        return components.url
    }
}
