public protocol ExchangeRateProvider: Sendable {
    func rate(from base: String, to quote: String) async throws -> ExchangeRate
}
