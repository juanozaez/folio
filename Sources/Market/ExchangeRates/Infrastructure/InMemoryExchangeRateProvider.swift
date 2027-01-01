import Foundation

public actor InMemoryExchangeRateProvider: ExchangeRateProvider {
    private let referenceRates: EURReferenceRates

    public init() {
        do {
            referenceRates = try Self.sampleReferenceRates()
        } catch {
            preconditionFailure("Invalid value in the fixed sample exchange rate fixture")
        }
    }

    public func rate(from base: String, to quote: String) async throws -> ExchangeRate {
        try referenceRates.rate(from: base, to: quote)
    }

    private static func sampleReferenceRates() throws -> EURReferenceRates {
        try EURReferenceRates(
            publishedOn: Date(timeIntervalSince1970: 1_798_675_200),
            unitsPerEUR: [
                "USD": decimal("1.0585"),
                "CAD": decimal("1.6200"),
                "AUD": decimal("1.6330"),
                "SEK": decimal("11.2275"),
            ]
        )
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in the fixed sample exchange rate fixture: \(value)")
    }
    return amount
}
