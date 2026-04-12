import SwiftUI
import SwiftData

struct RealEstateListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RealEstate.purchaseDate, order: .reverse) private var properties: [RealEstate]
    @State private var showingAddSheet = false

    var totalValue: Double {
        properties.filter { $0.status == "owned" }.reduce(0) { $0 + $1.currentValue }
    }

    var body: some View {
        NavigationStack {
            Group {
                if properties.isEmpty {
                    ContentUnavailableView(
                        "尚無房產紀錄",
                        systemImage: "house.fill",
                        description: Text("點擊右上角 + 新增房產")
                    )
                } else {
                    List {
                        Section {
                            HStack {
                                Text("持有房產總價值")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(Formatters.formatCurrency(totalValue))
                                    .font(.headline)
                                    .foregroundColor(.purple)
                            }
                        }

                        ForEach(properties) { property in
                            NavigationLink(destination: RealEstateDetailView(property: property)) {
                                RealEstateRow(property: property)
                            }
                        }
                        .onDelete { offsets in
                            for i in offsets { modelContext.delete(properties[i]) }
                        }
                    }
                }
            }
            .navigationTitle("房地產")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddRealEstateView()
            }
        }
    }
}

struct RealEstateRow: View {
    let property: RealEstate

    var body: some View {
        HStack(spacing: 12) {
            let ptype = PropertyType(rawValue: property.propertyType) ?? .apartment
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.purple.opacity(0.15))
                    .frame(width: 50, height: 50)
                Image(systemName: ptype.icon)
                    .font(.title3)
                    .foregroundColor(.purple)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(property.name)
                    .font(.headline)
                Text(property.address)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                HStack {
                    Text(ptype.displayName)
                    Text("· \(Formatters.formatNumber(property.area)) 坪")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(Formatters.formatCurrency(property.currentValue))
                    .font(.subheadline.bold())
                if property.monthlyPayment > 0 {
                    Text("月繳 \(Formatters.formatCurrency(property.monthlyPayment))")
                        .font(.caption2)
                        .foregroundColor(.red)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct RealEstateDetailView: View {
    @Bindable var property: RealEstate

    var body: some View {
        Form {
            Section("基本資訊") {
                TextField("名稱", text: $property.name)
                Picker("類型", selection: $property.propertyType) {
                    ForEach(PropertyType.allCases) { t in
                        Label(t.displayName, systemImage: t.icon).tag(t.rawValue)
                    }
                }
                TextField("地址", text: $property.address)
                HStack {
                    Text("坪數")
                    Spacer()
                    TextField("0", value: $property.area, format: .number)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                }
                Picker("狀態", selection: $property.status) {
                    Text("持有中").tag("owned")
                    Text("出租中").tag("rented_out")
                    Text("已售出").tag("sold")
                }
            }

            Section("財務資訊") {
                DatePicker("購入日期", selection: $property.purchaseDate, displayedComponents: .date)
                HStack {
                    Text("購入價格")
                    Spacer()
                    TextField("0", value: $property.purchasePrice, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("目前市值")
                    Spacer()
                    TextField("0", value: $property.currentValue, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                if property.rentalIncome > 0 {
                    HStack {
                        Text("租金收入 / 月")
                        Spacer()
                        TextField("0", value: $property.rentalIncome, format: .number)
                            .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                    }
                }
            }

            Section("貸款資訊") {
                TextField("貸款銀行", text: $property.mortgageBank)
                HStack {
                    Text("貸款金額")
                    Spacer()
                    TextField("0", value: $property.mortgageAmount, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("利率 (%)")
                    Spacer()
                    TextField("0", value: $property.mortgageRate, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("貸款年限")
                    Spacer()
                    TextField("20", value: $property.mortgageYears, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.numberPad)
                }
                HStack {
                    Text("月繳金額")
                    Spacer()
                    TextField("0", value: $property.monthlyPayment, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
            }

            Section("備註") {
                TextEditor(text: $property.notes)
                    .frame(minHeight: 60)
            }
        }
        .navigationTitle(property.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AddRealEstateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var propertyType: PropertyType = .apartment
    @State private var address = ""
    @State private var area: Double = 0
    @State private var purchasePrice: Double = 0
    @State private var currentValue: Double = 0

    var body: some View {
        NavigationStack {
            Form {
                TextField("名稱 (如: 信義區公寓)", text: $name)
                Picker("類型", selection: $propertyType) {
                    ForEach(PropertyType.allCases) { t in
                        Label(t.displayName, systemImage: t.icon).tag(t)
                    }
                }
                TextField("地址", text: $address)
                HStack {
                    Text("坪數")
                    Spacer()
                    TextField("0", value: $area, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("購入價格 (NT$)")
                    Spacer()
                    TextField("0", value: $purchasePrice, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
                HStack {
                    Text("目前市值 (NT$)")
                    Spacer()
                    TextField("0", value: $currentValue, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
            }
            .navigationTitle("新增房產")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        let p = RealEstate(
                            name: name, propertyType: propertyType.rawValue,
                            address: address, area: area,
                            purchasePrice: purchasePrice, currentValue: currentValue
                        )
                        modelContext.insert(p)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
