import Foundation

struct YahooSymbol: Equatable, Sendable {
    let value: String

    init?(ticker: String) {
        let normalized = ticker.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !normalized.isEmpty else {
            return nil
        }

        let parts = normalized.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2 else {
            value = normalized
            return
        }

        let venue = parts[0].trimmingCharacters(in: .whitespaces)
        let name = parts[1].trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, let suffix = Self.venueSuffixes[venue] else {
            return nil
        }

        value = name + suffix
    }

    private static let venueSuffixes: [String: String] = [
        "AMEX": "",
        "AMS": ".AS",
        "ASX": ".AX",
        "BER": ".BE",
        "BIT": ".MI",
        "BME": ".MC",
        "BRU": ".BR",
        "BSE": ".BO",
        "CPH": ".CO",
        "DUS": ".DU",
        "EBR": ".BR",
        "ELI": ".LS",
        "EPA": ".PA",
        "ETR": ".DE",
        "FRA": ".F",
        "HAM": ".HM",
        "HEL": ".HE",
        "HKG": ".HK",
        "ICE": ".IC",
        "JSE": ".JO",
        "KRX": ".KS",
        "KSC": ".KS",
        "LIS": ".LS",
        "LON": ".L",
        "LSE": ".L",
        "MAD": ".MC",
        "MEX": ".MX",
        "MIL": ".MI",
        "MUN": ".MU",
        "NASDAQ": "",
        "NSE": ".NS",
        "NYSE": "",
        "NZX": ".NZ",
        "OSL": ".OL",
        "OTC": "",
        "PAR": ".PA",
        "SAO": ".SA",
        "SHA": ".SS",
        "SHE": ".SZ",
        "SIX": ".SW",
        "SSE": ".SS",
        "STO": ".ST",
        "STU": ".SG",
        "SWX": ".SW",
        "TADAWUL": ".SR",
        "TSE": ".T",
        "TSX": ".TO",
        "TSXV": ".V",
        "TYO": ".T",
        "US": "",
        "VIE": ".VI",
        "VTX": ".SW",
        "XETRA": ".DE",
    ]
}
