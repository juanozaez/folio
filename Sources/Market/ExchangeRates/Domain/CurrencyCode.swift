import Foundation

public enum CurrencyCode {
    public static let eur = "EUR"

    public static func normalized(_ code: String) -> String {
        code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }
}
