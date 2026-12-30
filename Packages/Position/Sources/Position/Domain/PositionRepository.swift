import Foundation

/// Reads positions without exposing their storage or source to the application.
public protocol PositionRepository: Sendable {
    func loadPositions() async throws -> [Position]
}
