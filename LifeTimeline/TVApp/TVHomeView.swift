import SwiftUI
import SwiftData

struct TVHomeView: View {
    @Query(sort: \LifeEvent.date, order: .reverse) private var events: [LifeEvent]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \WealthRecord.date, order: .reverse) private var wealthRecords: [WealthRecord]
    @Query private var cars: [CarRecord]
    @Query private var properties: [RealEstate]
    @Query(sort: \HealthRecord.date, order: .reverse) private var healthRecords: [HealthRecord]
    @Query private var stocks: [StockRecord]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 40) {
                    // 標題
                    Text("人生履歷總覽")
                        .font(.largeTitle.bold())
                        .padding(.top, 40)

                    // 財富摘要
                    if let latest = wealthRecords.first {
                        TVWealthCard(record: latest)
                    }

                    // 統計卡片
                    HStack(spacing: 30) {
                        TVStatCard(title: "人生大事", value: "\(events.count)", icon: "star.fill", color: .orange)
                        TVStatCard(title: "消費紀錄", value: "\(expenses.count)", icon: "dollarsign.circle.fill", color: .green)
                        TVStatCard(title: "車輛", value: "\(cars.count)", icon: "car.fill", color: .blue)
                        TVStatCard(title: "房產", value: "\(properties.count)", icon: "house.fill", color: .purple)
                        TVStatCard(title: "健康紀錄", value: "\(healthRecords.count)", icon: "heart.fill", color: .red)
                        TVStatCard(title: "股票交易", value: "\(stocks.count)", icon: "chart.line.uptrend.xyaxis", color: .teal)
                    }
                    .padding(.horizontal, 60)

                    // 時間軸
                    if !events.isEmpty {
                        TVTimelineSection(events: Array(events.prefix(10)))
                    }

                    // 近期消費
                    if !expenses.isEmpty {
                        TVRecentExpensesSection(expenses: Array(expenses.prefix(8)))
                    }
                }
                .padding(.bottom, 60)
            }
        }
    }
}

struct TVWealthCard: View {
    let record: WealthRecord

    var body: some View {
        VStack(spacing: 20) {
            Text("淨資產")
                .font(.title3)
                .foregroundColor(.secondary)
            Text(Formatters.formatCurrency(record.netWorth))
                .font(.system(size: 60, weight: .bold))
                .foregroundColor(record.netWorth >= 0 ? .green : .red)

            HStack(spacing: 60) {
                VStack {
                    Text("總資產")
                        .foregroundColor(.secondary)
                    Text(Formatters.formatCurrency(record.totalAssets))
                        .font(.title3.bold())
                        .foregroundColor(.green)
                }
                VStack {
                    Text("總負債")
                        .foregroundColor(.secondary)
                    Text(Formatters.formatCurrency(record.totalLiabilities))
                        .font(.title3.bold())
                        .foregroundColor(.red)
                }
                VStack {
                    Text("月儲蓄")
                        .foregroundColor(.secondary)
                    Text(Formatters.formatCurrency(record.monthlySavings))
                        .font(.title3.bold())
                        .foregroundColor(record.monthlySavings >= 0 ? .green : .orange)
                }
            }
        }
        .padding(40)
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(20)
        .padding(.horizontal, 60)
    }
}

struct TVStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 48, weight: .bold))
            Text(title)
                .font(.title3)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(16)
    }
}

struct TVTimelineSection: View {
    let events: [LifeEvent]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("人生時間軸")
                .font(.title2.bold())
                .padding(.horizontal, 60)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(events) { event in
                        VStack(alignment: .leading, spacing: 8) {
                            let cat = LifeEventCategory(rawValue: event.category) ?? .other
                            HStack {
                                Image(systemName: cat.icon)
                                    .foregroundColor(.blue)
                                Text(cat.displayName)
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                            Text(event.title)
                                .font(.headline)
                                .lineLimit(2)
                            Text(Formatters.shortDate.string(from: event.date))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            if !event.eventDescription.isEmpty {
                                Text(event.eventDescription)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(3)
                            }
                        }
                        .frame(width: 280)
                        .padding()
                        .background(Color(.systemGray6).opacity(0.5))
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 60)
            }
        }
    }
}

struct TVRecentExpensesSection: View {
    let expenses: [Expense]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("近期消費")
                .font(.title2.bold())
                .padding(.horizontal, 60)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(expenses) { expense in
                    let cat = ExpenseCategory(rawValue: expense.category) ?? .other
                    VStack(spacing: 8) {
                        Image(systemName: cat.icon)
                            .font(.title2)
                            .foregroundColor(.orange)
                        Text(expense.title)
                            .font(.subheadline.bold())
                            .lineLimit(1)
                        Text(Formatters.formatCurrency(expense.amount))
                            .font(.caption)
                        Text(Formatters.shortDate.string(from: expense.date))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6).opacity(0.5))
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal, 60)
        }
    }
}

#Preview {
    TVHomeView()
        .modelContainer(DataContainer.create())
}
