import Foundation
import Transaction

public struct CalculateCash: Sendable {
    private let depositRepository: any CashDepositRepository
    private let searchTransactions: SearchTransactions

    public init(
        depositRepository: any CashDepositRepository,
        searchTransactions: SearchTransactions
    ) {
        self.depositRepository = depositRepository
        self.searchTransactions = searchTransactions
    }

    public func execute() async throws -> Cash {
        let deposits = try await depositRepository.search()
        let transactions = try await searchTransactions.execute()

        let income = deposits.reduce(Decimal.zero) { $0 + $1.amount }
        let spent = transactions
            .filter { $0.operation == .buy && $0.currencyCode == Cash.currencyCode }
            .reduce(Decimal.zero) { $0 + $1.totalAmount }

        return Cash(available: income - spent)
    }
}
