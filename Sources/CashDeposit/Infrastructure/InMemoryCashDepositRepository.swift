import Foundation

public actor InMemoryCashDepositRepository: CashDepositRepository {
    private var deposits: [CashDeposit]

    public init() {
        deposits = Self.sampleDeposits()
    }

    public func search() async throws -> [CashDeposit] {
        deposits
    }

    public func create(_ deposit: CashDeposit) async throws {
        deposits.append(deposit)
    }

    private static func sampleDeposits() -> [CashDeposit] {
        guard let id = UUID(uuidString: "00000000-0000-0000-0000-0000000000A1") else {
            preconditionFailure("Invalid value in the fixed sample cash deposit fixture")
        }
        do {
            return [
                try CashDeposit(
                    id: CashDepositID(rawValue: id),
                    date: Date(timeIntervalSince1970: 0),
                    amount: Decimal(10_000)
                )
            ]
        } catch {
            preconditionFailure("Invalid value in the fixed sample cash deposit fixture")
        }
    }
}
