import CashDeposit
import Combine
import NewCashDeposit
import NewTransaction
import Position
import Stock
import Transaction

@MainActor
final class PortfolioPresentationModel: ObservableObject {
    @Published private(set) var positions: [Position] = []
    @Published private(set) var cash: Cash?
    @Published private(set) var isLoading = false
    @Published private(set) var loadError: String?
    private(set) var hasLoadedPortfolio = false

    var totals: PortfolioTotals? {
        guard let cash else {
            return nil
        }
        return PortfolioTotals(positions: positions, cash: cash)
    }

    var summaries: [PositionSummary] {
        positions.map { PositionSummary($0, stock: stocks.stock(forTicker: $0.ticker)) }
    }

    private let stocks: any StockCatalog
    private let loadPositions: SearchPositions
    private let addTransaction: AddTransaction
    private let calculateCash: CalculateCash
    private let addCashDeposit: AddCashDeposit

    init(
        loadPositions: SearchPositions,
        addTransaction: AddTransaction,
        calculateCash: CalculateCash,
        addCashDeposit: AddCashDeposit,
        stocks: any StockCatalog
    ) {
        self.stocks = stocks
        self.loadPositions = loadPositions
        self.addTransaction = addTransaction
        self.calculateCash = calculateCash
        self.addCashDeposit = addCashDeposit
    }

    func reload() {
        isLoading = true
        loadError = nil

        Task {
            await loadFromUseCases()
            isLoading = false
        }
    }

    func add(_ input: NewTransactionInput) async throws {
        try await addTransaction.execute(
            type: input.operation,
            ticker: input.ticker,
            date: input.date,
            quantity: input.quantity,
            price: input.price,
            currencyCode: input.currencyCode
        )
        await loadFromUseCases()
    }

    func addDeposit(_ input: NewCashDepositInput) async throws {
        try await addCashDeposit.execute(date: input.date, amount: input.amount)
        await loadFromUseCases()
    }

    private func loadFromUseCases() async {
        do {
            let positions = try await loadPositions.execute()
            let cash = try await calculateCash.execute()
            self.positions = positions
            self.cash = cash
            loadError = nil
        } catch {
            loadError = "No se pudo cargar la cartera. Inténtalo de nuevo."
        }
        hasLoadedPortfolio = true
    }
}
