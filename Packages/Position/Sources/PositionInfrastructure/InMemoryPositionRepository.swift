import Foundation
import Position

/// In-memory adapter that returns Folio's fixed, deterministic sample portfolio.
public struct InMemoryPositionRepository: PositionRepository {
    public init() {}

    public func loadPositions() async throws -> [Position] {
        try Self.positions()
    }

    private static func positions() throws -> [Position] {
        [
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000001"),
                ticker: "AAPL",
                quantity: Decimal(12),
                purchasePrice: decimal("185.00"),
                currentPrice: decimal("185.00"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000002"),
                ticker: "MSFT",
                quantity: Decimal(5),
                purchasePrice: decimal("420.00"),
                currentPrice: decimal("420.00"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000003"),
                ticker: "NVDA",
                quantity: Decimal(8),
                purchasePrice: decimal("120.00"),
                currentPrice: decimal("120.00"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000004"),
                ticker: "ASML",
                quantity: Decimal(3),
                purchasePrice: decimal("680.00"),
                currentPrice: decimal("680.00"),
                currencyCode: "EUR"
            ),
        ]
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in the fixed sample fixture: \(value)")
    }
    return amount
}

private func positionID(_ value: String) -> PositionID {
    guard let id = UUID(uuidString: value) else {
        preconditionFailure("Invalid UUID in the fixed sample fixture: \(value)")
    }
    return PositionID(rawValue: id)
}
