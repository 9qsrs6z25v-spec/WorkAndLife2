import SwiftUI
import SwiftData

struct ExpenseDetailView: View {
    @Bindable var expense: Expense

    var body: some View {
        Form {
            Section("基本資訊") {
                TextField("標題", text: $expense.title)

                HStack {
                    Text("金額")
                    Spacer()
                    TextField("0", value: $expense.amount, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }

                Picker("類別", selection: $expense.category) {
                    ForEach(ExpenseCategory.allCases) { cat in
                        Label(cat.displayName, systemImage: cat.icon).tag(cat.rawValue)
                    }
                }

                DatePicker("日期", selection: $expense.date, displayedComponents: .date)
            }

            Section("付款方式") {
                Picker("付款方式", selection: $expense.paymentMethod) {
                    ForEach(PaymentMethod.allCases) { method in
                        Text(method.displayName).tag(method.rawValue)
                    }
                }

                Toggle("定期支出", isOn: $expense.isRecurring)

                if expense.isRecurring {
                    Picker("週期", selection: $expense.recurringInterval) {
                        Text("每週").tag("weekly")
                        Text("每月").tag("monthly")
                        Text("每年").tag("yearly")
                    }
                }
            }

            Section("備註") {
                TextEditor(text: $expense.note)
                    .frame(minHeight: 60)
            }
        }
        .navigationTitle("編輯消費")
        .navigationBarTitleDisplayMode(.inline)
    }
}
