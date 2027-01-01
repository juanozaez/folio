import Foundation
@testable import StockPrices

struct PriceTransportFailure: Error, Equatable {}

final class RecordingPriceTransport: @unchecked Sendable {
    enum Outcome: Sendable {
        case reply(statusCode: Int, body: Data)
        case networkFailure
    }

    private let outcome: Outcome
    private let lock = NSLock()
    private var urls: [URL] = []

    init(outcome: Outcome) {
        self.outcome = outcome
    }

    var requestedURLs: [URL] {
        lock.withLock { urls }
    }

    func send(_ url: URL) async throws -> YahooHTTPReply {
        lock.withLock { urls.append(url) }

        switch outcome {
        case let .reply(statusCode, body):
            return YahooHTTPReply(statusCode: statusCode, body: body)
        case .networkFailure:
            throw PriceTransportFailure()
        }
    }

    func transport() -> @Sendable (URL) async throws -> YahooHTTPReply {
        { url in try await self.send(url) }
    }
}
