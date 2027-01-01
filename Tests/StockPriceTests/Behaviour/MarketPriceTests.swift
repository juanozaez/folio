import Foundation
import StockPrice
import Testing

@Test func marketPriceKeepsTheQuotedPriceAndCurrency() throws {
    let quote = try MarketPrice(price: decimal("232.50"), currencyCode: "USD")

    #expect(quote.price == decimal("232.50"))
    #expect(quote.currencyCode == "USD")
}

@Test func marketPriceNormalizesTheCurrencyCode() throws {
    let quote = try MarketPrice(price: decimal("640.00"), currencyCode: "  EUR  ")

    #expect(quote.currencyCode == "EUR")
}

@Test func marketPriceRejectsNonPositivePrice() {
    for price in [Decimal.zero, Decimal(-1)] {
        #expect(throws: MarketPriceError.priceMustBePositive) {
            try MarketPrice(price: price, currencyCode: "USD")
        }
    }
}

@Test func marketPriceRejectsEmptyCurrencyCode() {
    for currencyCode in ["", "   "] {
        #expect(throws: MarketPriceError.currencyCodeMustNotBeEmpty) {
            try MarketPrice(price: decimal("10.00"), currencyCode: currencyCode)
        }
    }
}

private func decimal(_ value: String) -> Decimal {
    guard let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else {
        preconditionFailure("Invalid decimal in test fixture: \(value)")
    }
    return amount
}
