import Foundation

enum CompanyDirectory {
    private static let names: [String: String] = [
        "AAPL": "Apple Inc.",
        "ASML": "ASML Holding",
        "MSFT": "Microsoft Corp.",
        "NVDA": "NVIDIA Corp.",
    ]

    static func name(forTicker ticker: String) -> String {
        names[ticker.uppercased()] ?? ticker
    }
}
