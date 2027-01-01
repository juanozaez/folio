import Foundation

enum YahooQuoteFixtures {
    static func quote(
        symbol: String = "ASML.AS",
        currency: String? = "EUR",
        marketPrice: String? = nil,
        closes: [String?] = []
    ) -> Data {
        let currencyField = currency.map { "\"currency\": \"\($0)\"," } ?? ""
        let priceField = marketPrice.map { "\"regularMarketPrice\": \($0)," } ?? ""
        let closeField = closes.map { $0 ?? "null" }.joined(separator: ", ")

        let json = """
        {
          "chart": {
            "result": [
              {
                "meta": {
                  \(currencyField)
                  \(priceField)
                  "symbol": "\(symbol)"
                },
                "timestamp": [1767225600],
                "indicators": {
                  "quote": [
                    { "close": [\(closeField)] }
                  ]
                }
              }
            ],
            "error": null
          }
        }
        """
        return Data(json.utf8)
    }

    static let delistedSymbol = Data("""
    {
      "chart": {
        "result": null,
        "error": { "code": "Not Found", "description": "No data found, symbol may be delisted" }
      }
    }
    """.utf8)

    static let throttled = Data("<html><body>Too Many Requests</body></html>".utf8)
}
