import Foundation
@testable import ExchangeRates

enum RateFixtures {
    static let publishedOn = Date(timeIntervalSince1970: 1_798_675_200)

    static func referenceRates() throws -> EURReferenceRates {
        try EURReferenceRates(
            publishedOn: publishedOn,
            unitsPerEUR: [
                "USD": decimal("1.25"),
                "CAD": decimal("1.50"),
                "AUD": decimal("1.60"),
                "SEK": decimal("11.00"),
            ]
        )
    }
}
