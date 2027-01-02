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

    static func logoURLs() -> [URL] {
        guard let directory = Bundle.module.url(forResource: "CompanyLogos", withExtension: nil) else {
            return []
        }
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return files.filter { $0.pathExtension == "png" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
}
