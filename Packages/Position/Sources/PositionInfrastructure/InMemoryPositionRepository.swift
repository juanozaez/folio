import Foundation
import Position

/// In-memory adapter that returns Folio's approved, deterministic sample portfolio.
public struct InMemoryPositionRepository: PositionRepository {
    public init() {}

    public func loadPositions() async throws -> [Position] {
        try PositionMother.makeApprovedPortfolio()
    }
}
