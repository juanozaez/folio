import Foundation

enum NewCashDepositField: Hashable, Sendable {
    case amount
}

public struct NewCashDepositInput: Sendable {
    public let date: Date
    public let amount: Decimal

    public init(date: Date, amount: Decimal) {
        self.date = date
        self.amount = amount
    }
}

struct NewCashDepositForm: Equatable {
    enum Validation {
        case ready(NewCashDepositInput)
        case invalid([NewCashDepositField: String])
    }

    var date = Date()
    var amount = ""

    func validate() -> Validation {
        guard let parsedAmount = Self.amount(from: amount) else {
            return .invalid([.amount: Self.amountErrorMessage(for: amount)])
        }
        guard parsedAmount > .zero else {
            return .invalid([.amount: Self.positiveAmountMessage])
        }
        return .ready(NewCashDepositInput(date: date, amount: parsedAmount))
    }

    private static let positiveAmountMessage = "El importe debe ser mayor que cero."

    private static func amount(from text: String) -> Decimal? {
        let normalized = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        let magnitude = normalized.hasPrefix("-") ? normalized.dropFirst() : Substring(normalized)
        guard !magnitude.isEmpty,
              magnitude.allSatisfy({ $0.isASCII && ($0.isNumber || $0 == ".") }),
              magnitude.filter({ $0 == "." }).count <= 1,
              magnitude != "."
        else {
            return nil
        }
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }

    private static func amountErrorMessage(for text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Obligatorio."
            : "Usa un número, por ejemplo 12,5."
    }
}
