import SwiftUI

@main
struct FolioApp: App {
    var body: some Scene {
        WindowGroup {
            Color(nsColor: .windowBackgroundColor)
                .frame(minWidth: 900, minHeight: 600)
        }
        .windowResizability(.contentSize)
    }
}
