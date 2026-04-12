import SwiftUI
import SwiftData

struct CarListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CarRecord.purchaseDate, order: .reverse) private var cars: [CarRecord]
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if cars.isEmpty {
                    ContentUnavailableView(
                        "尚無車輛紀錄",
                        systemImage: "car.fill",
                        description: Text("點擊右上角 + 新增車輛")
                    )
                } else {
                    List {
                        ForEach(cars) { car in
                            NavigationLink(destination: CarDetailView(car: car)) {
                                CarRow(car: car)
                            }
                        }
                        .onDelete { offsets in
                            for i in offsets { modelContext.delete(cars[i]) }
                        }
                    }
                }
            }
            .navigationTitle("汽車履歷")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddCarView()
            }
        }
    }
}

struct CarRow: View {
    let car: CarRecord

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 50, height: 50)
                Image(systemName: "car.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("\(car.brand) \(car.model)")
                    .font(.headline)
                HStack {
                    Text("\(car.year)年")
                    if !car.licensePlate.isEmpty {
                        Text("· \(car.licensePlate)")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)

                Text(Formatters.formatNumber(car.currentMileage) + " km")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text(car.status == "owned" ? "持有中" : car.status == "sold" ? "已售出" : "已報廢")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(car.status == "owned" ? Color.green.opacity(0.2) : Color.gray.opacity(0.2))
                    .foregroundColor(car.status == "owned" ? .green : .gray)
                    .cornerRadius(8)
                Text(Formatters.formatCurrency(car.purchasePrice))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct CarDetailView: View {
    @Bindable var car: CarRecord
    @Environment(\.modelContext) private var modelContext
    @State private var showAddMaintenance = false

    var body: some View {
        List {
            Section("車輛資訊") {
                TextField("品牌", text: $car.brand)
                TextField("型號", text: $car.model)
                HStack {
                    Text("年份")
                    Spacer()
                    TextField("年份", value: $car.year, format: .number)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.numberPad)
                }
                TextField("車牌", text: $car.licensePlate)
                TextField("顏色", text: $car.color)

                Picker("燃料", selection: $car.fuelType) {
                    ForEach(FuelType.allCases) { f in
                        Text(f.displayName).tag(f.rawValue)
                    }
                }

                Picker("狀態", selection: $car.status) {
                    Text("持有中").tag("owned")
                    Text("已售出").tag("sold")
                    Text("已報廢").tag("scrapped")
                }
            }

            Section("財務") {
                DatePicker("購入日期", selection: $car.purchaseDate, displayedComponents: .date)
                HStack {
                    Text("購入價格")
                    Spacer()
                    TextField("0", value: $car.purchasePrice, format: .number)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                }
                HStack {
                    Text("目前里程 (km)")
                    Spacer()
                    TextField("0", value: $car.currentMileage, format: .number)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                }
            }

            Section {
                ForEach(car.maintenanceRecords.sorted { $0.date > $1.date }) { record in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            let mt = MaintenanceType(rawValue: record.maintenanceType)
                            Text(mt?.displayName ?? record.maintenanceType)
                                .font(.subheadline.bold())
                            Spacer()
                            Text(Formatters.formatCurrency(record.cost))
                                .font(.subheadline)
                                .foregroundColor(.orange)
                        }
                        HStack {
                            Text(Formatters.shortDate.string(from: record.date))
                            if record.mileage > 0 {
                                Text("· \(Formatters.formatNumber(record.mileage)) km")
                            }
                            if !record.shop.isEmpty {
                                Text("· \(record.shop)")
                            }
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            } header: {
                HStack {
                    Text("保養紀錄")
                    Spacer()
                    Button(action: { showAddMaintenance = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }

            Section("備註") {
                TextEditor(text: $car.notes)
                    .frame(minHeight: 60)
            }
        }
        .navigationTitle("\(car.brand) \(car.model)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddMaintenance) {
            AddMaintenanceView(car: car)
        }
    }
}

struct AddCarView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var brand = ""
    @State private var model = ""
    @State private var year = Calendar.current.component(.year, from: .now)
    @State private var licensePlate = ""
    @State private var color = ""
    @State private var purchasePrice: Double = 0
    @State private var fuelType: FuelType = .gasoline

    var body: some View {
        NavigationStack {
            Form {
                Section("車輛資訊") {
                    TextField("品牌 (如: Toyota)", text: $brand)
                    TextField("型號 (如: Camry)", text: $model)
                    HStack {
                        Text("年份")
                        Spacer()
                        TextField("年份", value: $year, format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                    }
                    TextField("車牌", text: $licensePlate)
                    TextField("顏色", text: $color)
                    Picker("燃料類型", selection: $fuelType) {
                        ForEach(FuelType.allCases) { f in
                            Text(f.displayName).tag(f)
                        }
                    }
                }
                Section("購入價格") {
                    HStack {
                        Text("NT$")
                        TextField("0", value: $purchasePrice, format: .number)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("新增車輛")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        let car = CarRecord(
                            brand: brand, model: model, year: year,
                            licensePlate: licensePlate, color: color,
                            purchasePrice: purchasePrice,
                            fuelType: fuelType.rawValue
                        )
                        modelContext.insert(car)
                        dismiss()
                    }
                    .disabled(brand.isEmpty || model.isEmpty)
                }
            }
        }
    }
}

struct AddMaintenanceView: View {
    let car: CarRecord
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var maintenanceType: MaintenanceType = .oilChange
    @State private var date = Date.now
    @State private var mileage: Double = 0
    @State private var cost: Double = 0
    @State private var shop = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("類型", selection: $maintenanceType) {
                    ForEach(MaintenanceType.allCases) { t in
                        Text(t.displayName).tag(t)
                    }
                }
                DatePicker("日期", selection: $date, displayedComponents: .date)
                HStack {
                    Text("里程 (km)")
                    Spacer()
                    TextField("0", value: $mileage, format: .number)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                }
                HStack {
                    Text("費用 (NT$)")
                    Spacer()
                    TextField("0", value: $cost, format: .number)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                }
                TextField("保養廠", text: $shop)
                TextField("備註", text: $notes)
            }
            .navigationTitle("新增保養紀錄")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        let record = CarMaintenance(
                            maintenanceType: maintenanceType.rawValue,
                            date: date, mileage: mileage, cost: cost,
                            shop: shop, notes: notes
                        )
                        record.car = car
                        modelContext.insert(record)
                        dismiss()
                    }
                }
            }
        }
    }
}
