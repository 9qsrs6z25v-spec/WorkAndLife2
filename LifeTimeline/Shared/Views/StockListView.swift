import SwiftUI
import SwiftData

struct StockListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StockRecord.date, order: .reverse) private var records: [StockRecord]
    @State private var showingAddSheet = false

    // 計算持有股票的淨數量
    var holdings: [(code: String, name: String, shares: Double, avgCost: Double)] {
        var dict: [String: (name: String, totalShares: Double, totalCost: Double)] = [:]
        for r in records {
            var entry = dict[r.stockCode] ?? (name: r.stockName, totalShares: 0, totalCost: 0)
            entry.name = r.stockName
            if r.transactionType == "buy" {
                entry.totalShares += r.shares
                entry.totalCost += r.totalAmount
            } else if r.transactionType == "sell" {
                entry.totalShares -= r.shares
                entry.totalCost -= r.totalAmount
            }
            dict[r.stockCode] = entry
        }
        return dict.compactMap { key, val in
            guard val.totalShares > 0 else { return nil }
            let avg = val.totalCost / val.totalShares
            return (code: key, name: val.name, shares: val.totalShares, avgCost: avg)
        }.sorted { $0.code < $1.code }
    }

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView(
                        "尚無股票紀錄",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("點擊右上角 + 開始記錄股票交易")
                    )
                } else {
                    List {
                        if !holdings.isEmpty {
                            Section("目前持股") {
                                ForEach(holdings, id: \.code) { h in
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text("\(h.name) (\(h.code))")
                                                .font(.subheadline.bold())
                                            Text("\(Formatters.formatNumber(h.shares)) 股")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            Text("均價 \(Formatters.formatNumber(h.avgCost))")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                            }
                        }

                        Section("交易紀錄") {
                            ForEach(records) { record in
                                NavigationLink(destination: StockDetailView(record: record)) {
                                    StockRow(record: record)
                                }
                            }
                            .onDelete { offsets in
                                for i in offsets { modelContext.delete(records[i]) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("股票投資")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddStockRecordView()
            }
        }
    }
}

struct StockRow: View {
    let record: StockRecord

    var body: some View {
        HStack(spacing: 12) {
            let ttype = TransactionType(rawValue: record.transactionType) ?? .buy
            ZStack {
                Circle()
                    .fill(ttype == .buy ? Color.green.opacity(0.15) :
                          ttype == .sell ? Color.red.opacity(0.15) : Color.orange.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: ttype.icon)
                    .foregroundColor(ttype == .buy ? .green : ttype == .sell ? .red : .orange)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("\(record.stockName) (\(record.stockCode))")
                    .font(.subheadline.bold())
                HStack {
                    Text(ttype.displayName)
                        .font(.caption2)
                        .foregroundColor(ttype == .buy ? .green : ttype == .sell ? .red : .orange)
                    Text("· \(Formatters.formatNumber(record.shares)) 股")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text("@ \(Formatters.formatNumber(record.pricePerShare))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text(Formatters.formatCurrency(record.totalAmount))
                    .font(.subheadline.bold())
                Text(Formatters.shortDate.string(from: record.date))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct StockDetailView: View {
    @Bindable var record: StockRecord

    var body: some View {
        Form {
            Section("股票資訊") {
                TextField("股票代號", text: $record.stockCode)
                TextField("股票名稱", text: $record.stockName)
                Picker("市場", selection: $record.market) {
                    ForEach(StockMarket.allCases) { m in
                        Text(m.displayName).tag(m.rawValue)
                    }
                }
            }

            Section("交易資訊") {
                Picker("交易類型", selection: $record.transactionType) {
                    ForEach(TransactionType.allCases) { t in
                        Text(t.displayName).tag(t.rawValue)
                    }
                }
                DatePicker("日期", selection: $record.date, displayedComponents: .date)
                HStack {
                    Text("股數")
                    Spacer()
                    TextField("0", value: $record.shares, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("每股價格")
                    Spacer()
                    TextField("0", value: $record.pricePerShare, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("總金額")
                    Spacer()
                    TextField("0", value: $record.totalAmount, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("手續費")
                    Spacer()
                    TextField("0", value: $record.fee, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("交易稅")
                    Spacer()
                    TextField("0", value: $record.tax, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
            }

            Section("備註") {
                TextEditor(text: $record.notes)
                    .frame(minHeight: 60)
            }
        }
        .navigationTitle("\(record.stockName)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AddStockRecordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var stockCode = ""
    @State private var stockName = ""
    @State private var market: StockMarket = .twse
    @State private var transactionType: TransactionType = .buy
    @State private var shares: Double = 0
    @State private var pricePerShare: Double = 0
    @State private var fee: Double = 0
    @State private var tax: Double = 0
    @State private var date = Date.now

    var totalAmount: Double { shares * pricePerShare }

    var body: some View {
        NavigationStack {
            Form {
                Section("股票") {
                    TextField("股票代號 (如: 2330)", text: $stockCode)
                    TextField("股票名稱 (如: 台積電)", text: $stockName)
                    Picker("市場", selection: $market) {
                        ForEach(StockMarket.allCases) { m in
                            Text(m.displayName).tag(m)
                        }
                    }
                }

                Section("交易") {
                    Picker("交易類型", selection: $transactionType) {
                        ForEach(TransactionType.allCases) { t in
                            Text(t.displayName).tag(t)
                        }
                    }
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                    HStack {
                        Text("股數")
                        Spacer()
                        TextField("0", value: $shares, format: .number)
                            .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("每股價格")
                        Spacer()
                        TextField("0", value: $pricePerShare, format: .number)
                            .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("總金額")
                        Spacer()
                        Text(Formatters.formatCurrency(totalAmount))
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("手續費")
                        Spacer()
                        TextField("0", value: $fee, format: .number)
                            .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("交易稅")
                        Spacer()
                        TextField("0", value: $tax, format: .number)
                            .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("新增股票交易")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        let record = StockRecord(
                            stockCode: stockCode, stockName: stockName,
                            market: market.rawValue, transactionType: transactionType.rawValue,
                            shares: shares, pricePerShare: pricePerShare,
                            totalAmount: totalAmount, fee: fee, tax: tax, date: date
                        )
                        modelContext.insert(record)
                        dismiss()
                    }
                    .disabled(stockCode.isEmpty || stockName.isEmpty || shares <= 0)
                }
            }
        }
    }
}
