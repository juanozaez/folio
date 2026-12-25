import Position

struct StubPositionRepository: PositionRepository {
    let positions: [Position]

    func loadPositions() async throws -> [Position] {
        positions
    }
}
