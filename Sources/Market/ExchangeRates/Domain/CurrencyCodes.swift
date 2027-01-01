import Foundation

enum CurrencyCodes {
    static let eur = "EUR"

    static func normalized(_ code: String) -> String {
        code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }
}
