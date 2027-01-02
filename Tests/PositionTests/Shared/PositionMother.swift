import Foundation
import Position
import Stock

public final class PositionMother {
    private init() {}

    public static func testPosition() throws -> Position {
        try Position(
            id: positionID("00000000-0000-0000-0000-000000000099"),
            stock: Stock(ticker: "TEST", name: "TEST"),
            quantity: decimal("1.25"),
            purchasePrice: decimal("10.00"),
            currentPrice: decimal("11.00"),
            currencyCode: "USD"
        )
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
