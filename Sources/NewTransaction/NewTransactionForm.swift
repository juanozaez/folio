import Foundation
import Transaction

enum NewTransactionField: Hashable, Sendable {
    case ticker
    case quantity
    case price
    case currencyCode
}

public struct NewTransactionInput: Sendable {
    public let operation: TransactionOperation
    public let ticker: String
    public let date: Date
    public let quantity: Decimal
    public let price: Decimal
    public let currencyCode: String
}

struct NewTransactionForm: Equatable {
    enum Validation {
        case ready(NewTransactionInput)
        case invalid([NewTransactionField: String])
    }

    var operation: TransactionOperation = .buy
    var ticker = ""
    var date = Date()
    var quantity = ""
    var price = ""
    var currencyCode = "USD"

    func validate() -> Validation {
        var errors: [NewTransactionField: String] = [:]

        let quantityAmount: Decimal?
        if let parsed = Self.amount(from: quantity) {
            quantityAmount = parsed
        } else {
            errors[.quantity] = Self.amountErrorMessage(for: quantity)
            quantityAmount = nil
        }

        let priceAmount: Decimal?
        if let parsed = Self.amount(from: price) {
            priceAmount = parsed
        } else {
            errors[.price] = Self.amountErrorMessage(for: price)
            priceAmount = nil
        }

        guard errors.isEmpty, let quantityAmount, let priceAmount else {
            return .invalid(errors)
        }

        return .ready(
            NewTransactionInput(
                operation: operation,
                ticker: ticker,
                date: date,
                quantity: quantityAmount,
                price: priceAmount,
                currencyCode: currencyCode
            )
        )
    }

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
