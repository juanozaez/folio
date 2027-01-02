import Foundation

enum StockLogos {
    private static let folder = "StockLogos"

    static func url(forTicker ticker: String) -> URL? {
        let fileName = Stock.normalizedTicker(ticker).replacingOccurrences(of: ":", with: "-")
        guard !fileName.isEmpty else {
            return nil
        }
        return Bundle.module.url(forResource: fileName, withExtension: "png", subdirectory: folder)
    }

    static func urls() -> [URL] {
        guard let directory = Bundle.module.url(forResource: folder, withExtension: nil) else {
            return []
        }
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return files.filter { $0.pathExtension == "png" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
}
