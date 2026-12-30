import Foundation
import Position

final class PositionMother {
    private init() {}

    static func testPosition() throws -> Position {
        try Position(
            id: positionID("00000000-0000-0000-0000-000000000099"),
            ticker: "TEST",
            quantity: decimal("1.25"),
            purchasePrice: decimal("10.00"),
            currentPrice: decimal("11.00"),
            currencyCode: "USD"
        )
    }

    static func samplePortfolio() throws -> [Position] {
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
            )
        ]
    }

    private static func decimal(_ value: String) -> Decimal {
        guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
            preconditionFailure("Invalid decimal in the fixed test fixture: \(value)")
        }
        return amount
    }

    private static func positionID(_ value: String) -> PositionID {
        guard let id = UUID(uuidString: value) else {
            preconditionFailure("Invalid UUID in the fixed test fixture: \(value)")
        }
        return PositionID(rawValue: id)
    }
}
