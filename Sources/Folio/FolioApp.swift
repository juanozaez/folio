import Position
import PositionInfrastructure
import SwiftUI

@main
struct FolioApp: App {
    var body: some Scene {
        WindowGroup {
            PortfolioView(loadPositions: LoadPositions(repository: InMemoryPositionRepository()))
        }
    }
}
