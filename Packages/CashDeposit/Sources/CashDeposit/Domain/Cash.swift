import Foundation

public struct Cash: Equatable, Sendable {
    public static let currencyCode = "EUR"

    public let available: Decimal

    public init(available: Decimal) {
        self.available = available
    }
}
