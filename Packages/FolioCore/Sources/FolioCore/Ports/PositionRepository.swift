import Foundation

/// Reads positions without exposing their storage or source to Core.
public protocol PositionRepository: Sendable {
    func loadPositions() async throws -> [Position]
}
