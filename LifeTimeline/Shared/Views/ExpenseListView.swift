import SwiftUI
import SwiftData

struct ExpenseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @State private var showingAddSheet = false
    @State private var selectedCategory: ExpenseCategory?
    @State private var searchText = ""

    var filteredExpenses: [Expense] {
        var result = expenses
        if let cat = selectedCategory {
            result = result.filter { $0.category == cat.rawValue }
        }
        if !searchText.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
        return result
    }

    var totalAmount: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 總計金額
                HStack {
                    VStack(alignment: .leading) {
                        Text("篩選合計")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(Formatters.formatCurrency(totalAmount))
                            .font(.title2.bold())
                            .foregroundColor(.orange)
                    }
                    Spacer()
                    Text("\(filteredExpenses.count) 筆")
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemBackground))

                // 分類篩選
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "全部", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(ExpenseCategory.allCases) { cat in
                            FilterChip(
                                title: cat.displayName,
                                icon: cat.icon,
                                isSelected: selectedCategory == cat
                            ) {
                                selectedCategory = selectedCategory == cat ? nil : cat
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                if filteredExpenses.isEmpty {
                    ContentUnavailableView(
                        "尚無消費紀錄",
                        systemImage: "dollarsign.circle",
                        description: Text("點擊右上角 + 開始記錄消費")
                    )
                } else {
                    List {
                        ForEach(filteredExpenses) { expense in
                            NavigationLink(destination: ExpenseDetailView(expense: expense)) {
                                ExpenseRow(expense: expense)
                            }
                        }
                        .onDelete(perform: deleteExpenses)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("消費紀錄")
            .searchable(text: $searchText, prompt: "搜尋消費")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddExpenseView()
            }
        }
    }

    private func deleteExpenses(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredExpenses[index])
        }
    }
}

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            let cat = ExpenseCategory(rawValue: expense.category) ?? .other
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: cat.icon)
                    .foregroundColor(.orange)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.title)
                    .font(.subheadline.bold())
                HStack(spacing: 4) {
                    Text(cat.displayName)
                        .font(.caption2)
                        .foregroundColor(.orange)
                    Text("·")
                        .foregroundColor(.secondary)
                    Text(Formatters.shortDate.string(from: expense.date))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Text(Formatters.formatCurrency(expense.amount))
                .font(.subheadline.bold())
                .foregroundColor(expense.category == "income" ? .green : .primary)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    ExpenseListView()
        .modelContainer(DataContainer.create())
}
