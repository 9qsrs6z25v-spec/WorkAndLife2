import SwiftUI

struct AssetHubView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    WealthListView()
                } label: {
                    Label {
                        VStack(alignment: .leading) {
                            Text("財富總覽")
                                .font(.headline)
                            Text("資產淨值追蹤")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } icon: {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                    }
                }
                .padding(.vertical, 4)

                NavigationLink {
                    StockListView()
                } label: {
                    Label {
                        VStack(alignment: .leading) {
                            Text("股票投資")
                                .font(.headline)
                            Text("買賣紀錄與持股")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } icon: {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .foregroundColor(.teal)
                            .font(.title2)
                    }
                }
                .padding(.vertical, 4)

                NavigationLink {
                    RealEstateListView()
                } label: {
                    Label {
                        VStack(alignment: .leading) {
                            Text("房地產")
                                .font(.headline)
                            Text("不動產與貸款")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } icon: {
                        Image(systemName: "house.fill")
                            .foregroundColor(.purple)
                            .font(.title2)
                    }
                }
                .padding(.vertical, 4)

                NavigationLink {
                    CarListView()
                } label: {
                    Label {
                        VStack(alignment: .leading) {
                            Text("汽車履歷")
                                .font(.headline)
                            Text("車輛與保養紀錄")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } icon: {
                        Image(systemName: "car.fill")
                            .foregroundColor(.blue)
                            .font(.title2)
                    }
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("資產管理")
        }
    }
}

#Preview {
    AssetHubView()
        .modelContainer(DataContainer.create())
}
