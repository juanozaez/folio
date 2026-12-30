/// Loads the positions for the portfolio view through its read port.
public struct SearchPositions: Sendable {
    private let repository: any PositionRepository

    public init(repository: any PositionRepository) {
        self.repository = repository
    }

    public func execute() async throws -> [Position] {
        try await repository.loadPositions()
    }
}
