import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("總覽", systemImage: "chart.pie.fill")
                }
                .tag(0)

            TimelineListView()
                .tabItem {
                    Label("時間軸", systemImage: "clock.fill")
                }
                .tag(1)

            ExpenseListView()
                .tabItem {
                    Label("消費", systemImage: "dollarsign.circle.fill")
                }
                .tag(2)

            AssetHubView()
                .tabItem {
                    Label("資產", systemImage: "building.columns.fill")
                }
                .tag(3)

            HealthListView()
                .tabItem {
                    Label("健康", systemImage: "heart.fill")
                }
                .tag(4)
        }
        .tint(.blue)
    }
}

#Preview {
    MainTabView()
        .modelContainer(DataContainer.create())
}
