import Foundation
import StockPrices
import Testing

@Test func stockPriceKeepsTheQuotedPriceAndCurrency() throws {
    let quote = try StockPrice(price: decimal("232.50"), currencyCode: "USD")

    #expect(quote.price == decimal("232.50"))
    #expect(quote.currencyCode == "USD")
}

@Test func stockPriceNormalizesTheCurrencyCode() throws {
    let quote = try StockPrice(price: decimal("640.00"), currencyCode: "  EUR  ")

    #expect(quote.currencyCode == "EUR")
}

@Test func stockPriceRejectsNonPositivePrice() {
    for price in [Decimal.zero, Decimal(-1)] {
        #expect(throws: StockPriceError.priceMustBePositive) {
            try StockPrice(price: price, currencyCode: "USD")
        }
    }
}

@Test func stockPriceRejectsEmptyCurrencyCode() {
    for currencyCode in ["", "   "] {
        #expect(throws: StockPriceError.currencyCodeMustNotBeEmpty) {
            try StockPrice(price: decimal("10.00"), currencyCode: currencyCode)
        }
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in test fixture: \(value)")
    }
    return amount
}
