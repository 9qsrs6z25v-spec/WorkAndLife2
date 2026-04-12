import SwiftUI
import SwiftData

@main
struct LifeTimelineApp: App {
    let container = DataContainer.create()

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(container)
    }
}
