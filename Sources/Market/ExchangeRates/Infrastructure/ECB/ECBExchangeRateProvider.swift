import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

struct ECBHTTPReply: Sendable {
    let statusCode: Int
    let body: Data
}

struct ECBExchangeRateProvider: ExchangeRateProvider {
    static let currencies = ["USD", "CAD", "AUD", "SEK"]

    private static let host = "data-api.ecb.europa.eu"
    private static let userAgent = "Folio/1.0 (macOS)"
    private static let timeout: TimeInterval = 20

    private let sender: @Sendable (URL) async throws -> ECBHTTPReply

    init(session: URLSession = .shared) {
        sender = { url in
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.timeoutInterval = Self.timeout
            request.setValue(Self.userAgent, forHTTPHeaderField: "User-Agent")
            request.setValue("text/csv", forHTTPHeaderField: "Accept")

            let (body, response) = try await session.data(for: request)
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            return ECBHTTPReply(statusCode: statusCode, body: body)
        }
    }

    init(sender: @escaping @Sendable (URL) async throws -> ECBHTTPReply) {
        self.sender = sender
    }

    func rate(from base: String, to quote: String) async throws -> ExchangeRate {
        try await referenceRates().rate(from: base, to: quote)
    }

    private func referenceRates() async throws -> EURReferenceRates {
        guard let url = feedURL() else {
            throw ExchangeRateError.providerUnavailable
        }

        let reply: ECBHTTPReply
        do {
            reply = try await sender(url)
        } catch {
            throw ExchangeRateError.providerUnavailable
        }
        guard (200..<300).contains(reply.statusCode) else {
            throw ExchangeRateError.providerUnavailable
        }

        return try ECBReferenceRatesFile.referenceRates(from: reply.body)
    }

    private func feedURL() -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = Self.host
        components.path = "/service/data/EXR/D." + Self.currencies.joined(separator: "+") + ".EUR.SP00.A"
        components.queryItems = [
            URLQueryItem(name: "lastNObservations", value: "1"),
            URLQueryItem(name: "format", value: "csvdata"),
        ]
        return components.url
    }
}
