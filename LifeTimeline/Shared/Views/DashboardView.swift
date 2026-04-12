import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(sort: \LifeEvent.date, order: .reverse) private var events: [LifeEvent]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query private var cars: [CarRecord]
    @Query private var properties: [RealEstate]
    @Query(sort: \WealthRecord.date, order: .reverse) private var wealthRecords: [WealthRecord]
    @Query(sort: \HealthRecord.date, order: .reverse) private var healthRecords: [HealthRecord]
    @Query private var stocks: [StockRecord]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // 財富總覽
                    wealthSummaryCard

                    // 快捷統計
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        StatCard(
                            title: "人生大事",
                            value: "\(events.count)",
                            icon: "star.fill",
                            color: .orange
                        )
                        StatCard(
                            title: "消費紀錄",
                            value: "\(expenses.count)",
                            icon: "dollarsign.circle.fill",
                            color: .green
                        )
                        StatCard(
                            title: "車輛",
                            value: "\(cars.filter { $0.status == "owned" }.count)",
                            icon: "car.fill",
                            color: .blue
                        )
                        StatCard(
                            title: "房產",
                            value: "\(properties.filter { $0.status == "owned" }.count)",
                            icon: "house.fill",
                            color: .purple
                        )
                        StatCard(
                            title: "健康紀錄",
                            value: "\(healthRecords.count)",
                            icon: "heart.fill",
                            color: .red
                        )
                        StatCard(
                            title: "股票交易",
                            value: "\(stocks.count)",
                            icon: "chart.line.uptrend.xyaxis",
                            color: .teal
                        )
                    }

                    // 最近事件
                    if !events.isEmpty {
                        recentEventsSection
                    }

                    // 本月消費
                    monthlyExpenseSection
                }
                .padding()
            }
            .navigationTitle("人生履歷")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var wealthSummaryCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.blue)
                Text("財富總覽")
                    .font(.headline)
                Spacer()
            }

            if let latest = wealthRecords.first {
                VStack(spacing: 8) {
                    HStack {
                        Text("淨資產")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(Formatters.formatCurrency(latest.netWorth))
                            .font(.title2.bold())
                            .foregroundColor(latest.netWorth >= 0 ? .green : .red)
                    }
                    Divider()
                    HStack {
                        VStack(alignment: .leading) {
                            Text("總資產")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(Formatters.formatCurrency(latest.totalAssets))
                                .font(.subheadline.bold())
                                .foregroundColor(.green)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("總負債")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(Formatters.formatCurrency(latest.totalLiabilities))
                                .font(.subheadline.bold())
                                .foregroundColor(.red)
                        }
                    }
                }
            } else {
                Text("尚未記錄財富資料")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }

    private var recentEventsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("最近事件")
                .font(.headline)

            ForEach(events.prefix(3)) { event in
                HStack {
                    let cat = LifeEventCategory(rawValue: event.category) ?? .other
                    Image(systemName: cat.icon)
                        .foregroundColor(.blue)
                        .frame(width: 30)
                    VStack(alignment: .leading) {
                        Text(event.title)
                            .font(.subheadline.bold())
                        Text(Formatters.shortDate.string(from: event.date))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }

    private var monthlyExpenseSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("本月消費")
                .font(.headline)

            let thisMonth = expenses.filter {
                Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month)
            }
            let total = thisMonth.reduce(0) { $0 + $1.amount }

            HStack {
                Text("共 \(thisMonth.count) 筆")
                    .foregroundColor(.secondary)
                Spacer()
                Text(Formatters.formatCurrency(total))
                    .font(.title3.bold())
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Text(value)
                .font(.title.bold())
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
}

#Preview {
    DashboardView()
        .modelContainer(DataContainer.create())
}
