import SwiftUI
import SwiftData

@main
struct LifeTimelineTVApp: App {
    let container = DataContainer.create()

    var body: some Scene {
        WindowGroup {
            TVHomeView()
        }
        .modelContainer(container)
    }
}
