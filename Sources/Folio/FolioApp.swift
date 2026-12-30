import Position
import SwiftUI

@main
struct FolioApp: App {
    var body: some Scene {
        WindowGroup {
            PortfolioView(loadPositions: SearchPositions(repository: InMemoryPositionRepository()))
        }
    }
}
