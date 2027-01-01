import Foundation

public struct Cash: Equatable, Sendable {
    public static let currencyCode = "EUR"

    public let available: Decimal?
    public let deposited: Decimal

    public init(available: Decimal?, deposited: Decimal) {
        self.available = available
        self.deposited = deposited
    }
}
