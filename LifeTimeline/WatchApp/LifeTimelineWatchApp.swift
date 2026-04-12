import SwiftUI
import SwiftData

@main
struct LifeTimelineWatchApp: App {
    let container = DataContainer.create()

    var body: some Scene {
        WindowGroup {
            WatchHomeView()
        }
        .modelContainer(container)
    }
}
