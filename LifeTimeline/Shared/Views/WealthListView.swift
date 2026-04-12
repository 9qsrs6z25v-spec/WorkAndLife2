import SwiftUI
import SwiftData

struct WealthListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WealthRecord.date, order: .reverse) private var records: [WealthRecord]
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView(
                        "尚無財富紀錄",
                        systemImage: "chart.bar.fill",
                        description: Text("定期記錄資產淨值，追蹤財富變化")
                    )
                } else {
                    List {
                        // 最新淨值
                        if let latest = records.first {
                            Section("最新淨資產") {
                                VStack(spacing: 12) {
                                    Text(Formatters.formatCurrency(latest.netWorth))
                                        .font(.largeTitle.bold())
                                        .foregroundColor(latest.netWorth >= 0 ? .green : .red)

                                    HStack(spacing: 24) {
                                        VStack {
                                            Text("總資產")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Text(Formatters.formatCurrency(latest.totalAssets))
                                                .font(.subheadline.bold())
                                                .foregroundColor(.green)
                                        }
                                        VStack {
                                            Text("總負債")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Text(Formatters.formatCurrency(latest.totalLiabilities))
                                                .font(.subheadline.bold())
                                                .foregroundColor(.red)
                                        }
                                    }

                                    Divider()

                                    // 資產明細
                                    VStack(spacing: 6) {
                                        wealthItem("現金存款", latest.cashAndDeposits)
                                        wealthItem("股票投資", latest.stocksValue)
                                        wealthItem("不動產", latest.realEstateValue)
                                        wealthItem("保險", latest.insuranceValue)
                                        wealthItem("車輛", latest.vehiclesValue)
                                        wealthItem("其他投資", latest.otherInvestments)
                                    }

                                    Divider()

                                    HStack {
                                        Text("月收入")
                                            .font(.caption)
                                        Spacer()
                                        Text(Formatters.formatCurrency(latest.monthlyIncome))
                                            .font(.caption.bold())
                                            .foregroundColor(.green)
                                    }
                                    HStack {
                                        Text("月支出")
                                            .font(.caption)
                                        Spacer()
                                        Text(Formatters.formatCurrency(latest.monthlyExpense))
                                            .font(.caption.bold())
                                            .foregroundColor(.red)
                                    }
                                    HStack {
                                        Text("月儲蓄")
                                            .font(.caption)
                                        Spacer()
                                        Text(Formatters.formatCurrency(latest.monthlySavings))
                                            .font(.caption.bold())
                                            .foregroundColor(latest.monthlySavings >= 0 ? .green : .red)
                                    }
                                }
                                .padding(.vertical, 8)
                            }
                        }

                        // 歷史紀錄
                        Section("歷史紀錄") {
                            ForEach(records) { record in
                                NavigationLink(destination: WealthDetailView(record: record)) {
                                    HStack {
                                        Text(Formatters.shortDate.string(from: record.date))
                                        Spacer()
                                        Text(Formatters.formatCurrency(record.netWorth))
                                            .foregroundColor(record.netWorth >= 0 ? .green : .red)
                                    }
                                }
                            }
                            .onDelete { offsets in
                                for i in offsets { modelContext.delete(records[i]) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("財富紀錄")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddWealthRecordView()
            }
        }
    }

    private func wealthItem(_ label: String, _ amount: Double) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text(Formatters.formatCurrency(amount))
                .font(.caption)
        }
    }
}

struct WealthDetailView: View {
    @Bindable var record: WealthRecord

    var body: some View {
        Form {
            Section("記錄日期") {
                DatePicker("日期", selection: $record.date, displayedComponents: .date)
            }

            Section("資產") {
                CurrencyField(label: "現金存款", value: $record.cashAndDeposits)
                CurrencyField(label: "股票投資", value: $record.stocksValue)
                CurrencyField(label: "不動產", value: $record.realEstateValue)
                CurrencyField(label: "保險", value: $record.insuranceValue)
                CurrencyField(label: "車輛", value: $record.vehiclesValue)
                CurrencyField(label: "其他投資", value: $record.otherInvestments)
            }

            Section("負債") {
                CurrencyField(label: "房貸餘額", value: $record.mortgageBalance)
                CurrencyField(label: "車貸餘額", value: $record.carLoanBalance)
                CurrencyField(label: "信用卡債", value: $record.creditCardDebt)
                CurrencyField(label: "其他貸款", value: $record.otherLoans)
            }

            Section("月收支") {
                CurrencyField(label: "月收入", value: $record.monthlyIncome)
                CurrencyField(label: "月支出", value: $record.monthlyExpense)
            }

            Section("備註") {
                TextEditor(text: $record.notes)
                    .frame(minHeight: 60)
            }
        }
        .navigationTitle("財富紀錄詳情")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CurrencyField: View {
    let label: String
    @Binding var value: Double

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("0", value: $value, format: .number)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
        }
    }
}

struct AddWealthRecordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var date = Date.now
    @State private var cashAndDeposits: Double = 0
    @State private var stocksValue: Double = 0
    @State private var realEstateValue: Double = 0
    @State private var insuranceValue: Double = 0
    @State private var otherInvestments: Double = 0
    @State private var vehiclesValue: Double = 0
    @State private var mortgageBalance: Double = 0
    @State private var carLoanBalance: Double = 0
    @State private var creditCardDebt: Double = 0
    @State private var otherLoans: Double = 0
    @State private var monthlyIncome: Double = 0
    @State private var monthlyExpense: Double = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("日期") {
                    DatePicker("記錄日期", selection: $date, displayedComponents: .date)
                }

                Section("資產") {
                    CurrencyField(label: "現金存款", value: $cashAndDeposits)
                    CurrencyField(label: "股票投資", value: $stocksValue)
                    CurrencyField(label: "不動產", value: $realEstateValue)
                    CurrencyField(label: "保險", value: $insuranceValue)
                    CurrencyField(label: "車輛", value: $vehiclesValue)
                    CurrencyField(label: "其他投資", value: $otherInvestments)
                }

                Section("負債") {
                    CurrencyField(label: "房貸餘額", value: $mortgageBalance)
                    CurrencyField(label: "車貸餘額", value: $carLoanBalance)
                    CurrencyField(label: "信用卡債", value: $creditCardDebt)
                    CurrencyField(label: "其他貸款", value: $otherLoans)
                }

                Section("月收支") {
                    CurrencyField(label: "月收入", value: $monthlyIncome)
                    CurrencyField(label: "月支出", value: $monthlyExpense)
                }
            }
            .navigationTitle("新增財富紀錄")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        let record = WealthRecord(
                            date: date,
                            cashAndDeposits: cashAndDeposits,
                            stocksValue: stocksValue,
                            realEstateValue: realEstateValue,
                            insuranceValue: insuranceValue,
                            otherInvestments: otherInvestments,
                            vehiclesValue: vehiclesValue,
                            mortgageBalance: mortgageBalance,
                            carLoanBalance: carLoanBalance,
                            creditCardDebt: creditCardDebt,
                            otherLoans: otherLoans,
                            monthlyIncome: monthlyIncome,
                            monthlyExpense: monthlyExpense
                        )
                        modelContext.insert(record)
                        dismiss()
                    }
                }
            }
        }
    }
}
