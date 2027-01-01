import Foundation
@testable import ExchangeRates

struct HTTPSenderFailure: Error, Equatable {}

final class RecordingHTTPSender: @unchecked Sendable {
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

    func send(_ url: URL) async throws -> ECBHTTPReply {
        lock.withLock { urls.append(url) }

        switch outcome {
        case let .reply(statusCode, body):
            return ECBHTTPReply(statusCode: statusCode, body: body)
        case .networkFailure:
            throw HTTPSenderFailure()
        }
    }

    func sender() -> @Sendable (URL) async throws -> ECBHTTPReply {
        { url in try await self.send(url) }
    }
}
