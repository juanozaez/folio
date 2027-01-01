import Foundation
@testable import NewCashDeposit
import Testing

@Test func formKeepsTheDateAndReadsTheAmountWithCommaAsDecimalSeparator() {
    var form = NewCashDepositForm()
    form.date = Date(timeIntervalSince1970: 1_767_225_600)
    form.amount = " 1250,50 "

    guard case .ready(let input) = form.validate() else {
        Issue.record("Expected a valid income")
        return
    }

    #expect(input.date == Date(timeIntervalSince1970: 1_767_225_600))
    #expect(input.amount == Decimal(string: "1250.50")!)
}

@Test func formRejectsAnEmptyAmount() {
    #expect(errors(NewCashDepositForm()) == [.amount: "Obligatorio."])
}

@Test func formRejectsTextThatIsNotANumber() {
    var form = NewCashDepositForm()

    for text in ["abc", "12,5,3", ",", "12 €"] {
        form.amount = text
        #expect(errors(form) == [.amount: "Usa un número, por ejemplo 12,5."])
    }
}

@Test func formRejectsZeroAndNegativeAmounts() {
    var form = NewCashDepositForm()

    for text in ["0", "0,00", "-0,01", "-1250"] {
        form.amount = text
        #expect(errors(form) == [.amount: "El importe debe ser mayor que cero."])
    }
}

private func errors(_ form: NewCashDepositForm) -> [NewCashDepositField: String]? {
    guard case .invalid(let errors) = form.validate() else {
        return nil
    }
    return errors
}
