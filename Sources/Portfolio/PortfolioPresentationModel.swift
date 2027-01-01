import Combine
import NewTransaction
import Position
import Transaction

@MainActor
final class PortfolioPresentationModel: ObservableObject {
    @Published private(set) var positions: [Position] = []
    @Published private(set) var isLoading = false
    @Published private(set) var loadError: String?

    private let loadPositions: SearchPositions
    private let addTransaction: AddTransaction

    init(loadPositions: SearchPositions, addTransaction: AddTransaction) {
        self.loadPositions = loadPositions
        self.addTransaction = addTransaction
    }

    func reload() {
        isLoading = true
        loadError = nil

        Task {
            await loadPositionsFromUseCase()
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
        await loadPositionsFromUseCase()
    }

    private func loadPositionsFromUseCase() async {
        do {
            positions = try await loadPositions.execute()
            loadError = nil
        } catch {
            loadError = "No se pudo cargar la cartera. Inténtalo de nuevo."
        }
    }
}
