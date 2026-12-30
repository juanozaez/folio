import Foundation
import Testing
@testable import Transaction
import TransactionTestSupport

struct TransactionTests {
    private let fixedDate = Date(timeIntervalSince1970: 1_767_225_600) // 2026-01-01T00:00:00Z
    private let fixedID = TransactionID(
        rawValue: UUID(uuidString: "00000000-0000-0000-0000-000000000101")!
    )

    @Test("Creates valid buy transaction and calculates total amount")
    func createsValidBuyTransaction() throws {
        let transaction = try TransactionMother.make(
            id: fixedID,
            operation: .buy,
            ticker: "AAPL",
            date: fixedDate,
            quantity: Decimal(string: "2.5")!,
            price: Decimal(string: "180.00")!,
            currencyCode: "USD"
        )

        #expect(transaction.id == fixedID)
        #expect(transaction.operation == .buy)
        #expect(transaction.ticker == "AAPL")
        #expect(transaction.date == fixedDate)
        #expect(transaction.quantity == Decimal(string: "2.5")!)
        #expect(transaction.price == Decimal(string: "180.00")!)
        #expect(transaction.currencyCode == "USD")
        #expect(transaction.totalAmount == Decimal(string: "450.00")!)
    }

    @Test("Creates valid sell transaction")
    func createsValidSellTransaction() throws {
        let transaction = try TransactionMother.make(
            id: fixedID,
            operation: .sell,
            ticker: "AAPL",
            date: fixedDate,
            quantity: Decimal(1),
            price: Decimal(200),
            currencyCode: "USD"
        )

        #expect(transaction.operation == .sell)
        #expect(transaction.totalAmount == Decimal(200))
    }

    @Test("Trims whitespace from ticker and currency code")
    func trimsWhitespaceFromTickerAndCurrency() throws {
        let transaction = try TransactionMother.make(
            id: fixedID,
            operation: .buy,
            ticker: "  ASML  ",
            date: fixedDate,
            quantity: Decimal(1),
            price: Decimal(700),
            currencyCode: " EUR "
        )

        #expect(transaction.ticker == "ASML")
        #expect(transaction.currencyCode == "EUR")
    }

    @Test("Allows zero price")
    func allowsZeroPrice() throws {
        let transaction = try TransactionMother.make(
            id: fixedID,
            operation: .buy,
            ticker: "AAPL",
            date: fixedDate,
            quantity: Decimal(1),
            price: .zero,
            currencyCode: "USD"
        )

        #expect(transaction.price == .zero)
        #expect(transaction.totalAmount == .zero)
    }

    @Test("Rejects empty or whitespace-only ticker")
    func rejectsEmptyTicker() {
        #expect(throws: TransactionError.tickerMustNotBeEmpty) {
            try TransactionMother.make(
                id: fixedID,
                operation: .buy,
                ticker: "   ",
                date: fixedDate,
                quantity: Decimal(1),
                price: Decimal(100),
                currencyCode: "USD"
            )
        }
    }

    @Test("Rejects zero or negative quantity")
    func rejectsNonPositiveQuantity() {
        #expect(throws: TransactionError.quantityMustBePositive) {
            try TransactionMother.make(
                id: fixedID,
                operation: .buy,
                ticker: "AAPL",
                date: fixedDate,
                quantity: .zero,
                price: Decimal(100),
                currencyCode: "USD"
            )
        }

        #expect(throws: TransactionError.quantityMustBePositive) {
            try TransactionMother.make(
                id: fixedID,
                operation: .sell,
                ticker: "AAPL",
                date: fixedDate,
                quantity: Decimal(-1),
                price: Decimal(100),
                currencyCode: "USD"
            )
        }
    }

    @Test("Rejects negative price")
    func rejectsNegativePrice() {
        #expect(throws: TransactionError.priceMustNotBeNegative) {
            try TransactionMother.make(
                id: fixedID,
                operation: .buy,
                ticker: "AAPL",
                date: fixedDate,
                quantity: Decimal(1),
                price: Decimal(-0.01),
                currencyCode: "USD"
            )
        }
    }

    @Test("Rejects empty currency code")
    func rejectsEmptyCurrencyCode() {
        #expect(throws: TransactionError.currencyCodeMustNotBeEmpty) {
            try TransactionMother.make(
                id: fixedID,
                operation: .buy,
                ticker: "AAPL",
                date: fixedDate,
                quantity: Decimal(1),
                price: Decimal(100),
                currencyCode: " "
            )
        }
    }
}
