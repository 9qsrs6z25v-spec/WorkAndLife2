import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var amount: Double = 0
    @State private var category: ExpenseCategory = .food
    @State private var date = Date.now
    @State private var paymentMethod: PaymentMethod = .cash
    @State private var note = ""
    @State private var isRecurring = false
    @State private var recurringInterval = "monthly"

    var body: some View {
        NavigationStack {
            Form {
                Section("基本資訊") {
                    TextField("標題", text: $title)

                    HStack {
                        Text("金額 (NT$)")
                        Spacer()
                        TextField("0", value: $amount, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    Picker("類別", selection: $category) {
                        ForEach(ExpenseCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.icon).tag(cat)
                        }
                    }

                    DatePicker("日期", selection: $date, displayedComponents: .date)
                }

                Section("付款") {
                    Picker("付款方式", selection: $paymentMethod) {
                        ForEach(PaymentMethod.allCases) { method in
                            Text(method.displayName).tag(method)
                        }
                    }

                    Toggle("定期支出", isOn: $isRecurring)

                    if isRecurring {
                        Picker("週期", selection: $recurringInterval) {
                            Text("每週").tag("weekly")
                            Text("每月").tag("monthly")
                            Text("每年").tag("yearly")
                        }
                    }
                }

                Section("備註") {
                    TextEditor(text: $note)
                        .frame(minHeight: 60)
                }
            }
            .navigationTitle("新增消費")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") { save() }
                        .disabled(title.isEmpty || amount <= 0)
                }
            }
        }
    }

    private func save() {
        let expense = Expense(
            title: title,
            amount: amount,
            category: category.rawValue,
            date: date,
            note: note,
            paymentMethod: paymentMethod.rawValue,
            isRecurring: isRecurring,
            recurringInterval: recurringInterval
        )
        modelContext.insert(expense)
        dismiss()
    }
}

#Preview {
    AddExpenseView()
        .modelContainer(DataContainer.create())
}
