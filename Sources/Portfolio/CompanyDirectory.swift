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

    static func logoURL(forTicker ticker: String) -> URL? {
        let symbol = ticker.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !symbol.isEmpty else {
            return nil
        }
        return Bundle.module.url(
            forResource: symbol,
            withExtension: "png",
            subdirectory: "CompanyLogos"
        )
    }
}
