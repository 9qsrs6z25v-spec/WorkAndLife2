import SwiftUI
import SwiftData

struct WatchHomeView: View {
    @Query(sort: \LifeEvent.date, order: .reverse) private var events: [LifeEvent]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \WealthRecord.date, order: .reverse) private var wealthRecords: [WealthRecord]
    @Query(sort: \HealthRecord.date, order: .reverse) private var healthRecords: [HealthRecord]

    var body: some View {
        NavigationStack {
            List {
                // 快速概覽
                Section("快速概覽") {
                    if let wealth = wealthRecords.first {
                        HStack {
                            Image(systemName: "dollarsign.circle.fill")
                                .foregroundColor(.green)
                            Text("淨資產")
                            Spacer()
                            Text(Formatters.formatCurrency(wealth.netWorth))
                                .font(.caption.bold())
                                .foregroundColor(wealth.netWorth >= 0 ? .green : .red)
                        }
                    }

                    let thisMonthExpenses = expenses.filter {
                        Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month)
                    }
                    let monthTotal = thisMonthExpenses.reduce(0) { $0 + $1.amount }
                    HStack {
                        Image(systemName: "cart.fill")
                            .foregroundColor(.orange)
                        Text("本月消費")
                        Spacer()
                        Text(Formatters.formatCurrency(monthTotal))
                            .font(.caption.bold())
                    }
                }

                // 最新健康數據
                if let health = healthRecords.first(where: { $0.weight != nil }) {
                    Section("健康") {
                        if let w = health.weight {
                            HStack {
                                Image(systemName: "scalemass.fill")
                                    .foregroundColor(.blue)
                                Text("體重")
                                Spacer()
                                Text("\(Formatters.formatNumber(w)) kg")
                                    .font(.caption.bold())
                            }
                        }
                        if let hr = health.heartRate {
                            HStack {
                                Image(systemName: "heart.fill")
                                    .foregroundColor(.red)
                                Text("心率")
                                Spacer()
                                Text("\(hr) bpm")
                                    .font(.caption.bold())
                            }
                        }
                    }
                }

                // 最近事件
                Section("最近事件") {
                    if events.isEmpty {
                        Text("尚無紀錄")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(events.prefix(5)) { event in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.title)
                                    .font(.caption.bold())
                                Text(Formatters.shortDate.string(from: event.date))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                // 快速新增
                Section("快速新增") {
                    NavigationLink(destination: WatchAddExpenseView()) {
                        Label("新增消費", systemImage: "plus.circle.fill")
                            .foregroundColor(.orange)
                    }
                }
            }
            .navigationTitle("人生履歷")
        }
    }
}

struct WatchAddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var amount: Double = 0
    @State private var category: ExpenseCategory = .food

    var body: some View {
        Form {
            TextField("標題", text: $title)

            Picker("類別", selection: $category) {
                ForEach(ExpenseCategory.allCases) { cat in
                    Text(cat.displayName).tag(cat)
                }
            }

            Button("儲存") {
                let expense = Expense(
                    title: title,
                    amount: amount,
                    category: category.rawValue
                )
                modelContext.insert(expense)
                dismiss()
            }
            .disabled(title.isEmpty)
        }
        .navigationTitle("新增消費")
    }
}

#Preview {
    WatchHomeView()
        .modelContainer(DataContainer.create())
}
