import Foundation
import Position

/// In-memory infrastructure adapter for Folio's approved sample portfolio.
public struct InMemoryPositionRepository: PositionRepository {
    private let positions: [Position]

    public init(positions: [Position]) {
        self.positions = positions
    }

    public init() throws {
        self.positions = try Self.approvedSamplePositions()
    }

    public func loadPositions() async throws -> [Position] {
        positions
    }

    private static func approvedSamplePositions() throws -> [Position] {
        [
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000001"),
                ticker: "AAPL",
                quantity: Decimal(4),
                purchasePrice: decimal("172.35"),
                currentPrice: decimal("181.20"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000002"),
                ticker: "MSFT",
                quantity: Decimal(2),
                purchasePrice: decimal("401.10"),
                currentPrice: decimal("417.80"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000003"),
                ticker: "NVDA",
                quantity: Decimal(3),
                purchasePrice: decimal("118.50"),
                currentPrice: decimal("126.40"),
                currencyCode: "USD"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000004"),
                ticker: "SAP",
                quantity: Decimal(5),
                purchasePrice: decimal("168.20"),
                currentPrice: decimal("174.60"),
                currencyCode: "EUR"
            ),
            try Position(
                id: positionID("00000000-0000-0000-0000-000000000005"),
                ticker: "VOW3",
                quantity: Decimal(6),
                purchasePrice: decimal("112.40"),
                currentPrice: decimal("109.75"),
                currencyCode: "EUR"
            )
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
