import SwiftUI
import SwiftData

struct HealthListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HealthRecord.date, order: .reverse) private var records: [HealthRecord]
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView(
                        "尚無健康紀錄",
                        systemImage: "heart.fill",
                        description: Text("點擊右上角 + 開始記錄健康狀況")
                    )
                } else {
                    List {
                        // 最新身體數據
                        if let latest = records.first(where: { $0.weight != nil || $0.bloodPressureSystolic != nil }) {
                            Section("最新數據") {
                                bodyMetricsCard(latest)
                            }
                        }

                        Section("紀錄列表") {
                            ForEach(records) { record in
                                NavigationLink(destination: HealthDetailView(record: record)) {
                                    HealthRow(record: record)
                                }
                            }
                            .onDelete { offsets in
                                for i in offsets { modelContext.delete(records[i]) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("健康紀錄")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddHealthRecordView()
            }
        }
    }

    @ViewBuilder
    private func bodyMetricsCard(_ record: HealthRecord) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            if let w = record.weight {
                MetricItem(label: "體重", value: "\(Formatters.formatNumber(w)) kg", icon: "scalemass.fill", color: .blue)
            }
            if let sys = record.bloodPressureSystolic, let dia = record.bloodPressureDiastolic {
                MetricItem(label: "血壓", value: "\(sys)/\(dia)", icon: "heart.fill", color: .red)
            }
            if let hr = record.heartRate {
                MetricItem(label: "心率", value: "\(hr) bpm", icon: "waveform.path.ecg", color: .green)
            }
            if let bs = record.bloodSugar {
                MetricItem(label: "血糖", value: "\(Formatters.formatNumber(bs))", icon: "drop.fill", color: .orange)
            }
            if let bf = record.bodyFat {
                MetricItem(label: "體脂", value: "\(Formatters.formatNumber(bf))%", icon: "figure.run", color: .purple)
            }
            if let bmi = record.bmi {
                MetricItem(label: "BMI", value: "\(Formatters.formatNumber(bmi))", icon: "person.fill", color: .teal)
            }
        }
    }
}

struct MetricItem: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(value)
                .font(.subheadline.bold())
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct HealthRow: View {
    let record: HealthRecord

    var body: some View {
        HStack(spacing: 12) {
            let rtype = HealthRecordType(rawValue: record.recordType) ?? .other
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: rtype.icon)
                    .foregroundColor(.red)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(record.title.isEmpty ? rtype.displayName : record.title)
                    .font(.subheadline.bold())
                HStack {
                    Text(rtype.displayName)
                        .font(.caption2)
                        .foregroundColor(.red)
                    if !record.hospital.isEmpty {
                        Text("· \(record.hospital)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text(Formatters.shortDate.string(from: record.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
                if record.cost > 0 {
                    Text(Formatters.formatCurrency(record.cost))
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
    }
}

struct HealthDetailView: View {
    @Bindable var record: HealthRecord

    var body: some View {
        Form {
            Section("基本資訊") {
                TextField("標題", text: $record.title)
                Picker("類型", selection: $record.recordType) {
                    ForEach(HealthRecordType.allCases) { t in
                        Label(t.displayName, systemImage: t.icon).tag(t.rawValue)
                    }
                }
                DatePicker("日期", selection: $record.date, displayedComponents: .date)
                TextField("醫院/診所", text: $record.hospital)
                TextField("醫師", text: $record.doctor)
                HStack {
                    Text("費用")
                    Spacer()
                    TextField("0", value: $record.cost, format: .number)
                        .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                }
            }

            Section("身體數據") {
                OptionalDoubleField(label: "體重 (kg)", value: $record.weight)
                OptionalDoubleField(label: "身高 (cm)", value: $record.height)
                OptionalIntField(label: "收縮壓", value: $record.bloodPressureSystolic)
                OptionalIntField(label: "舒張壓", value: $record.bloodPressureDiastolic)
                OptionalIntField(label: "心率 (bpm)", value: $record.heartRate)
                OptionalDoubleField(label: "血糖", value: $record.bloodSugar)
                OptionalDoubleField(label: "體脂率 (%)", value: $record.bodyFat)
                OptionalDoubleField(label: "BMI", value: $record.bmi)
            }

            Section("描述") {
                TextEditor(text: $record.recordDescription)
                    .frame(minHeight: 60)
            }

            Section("檢驗結果") {
                TextEditor(text: $record.labResults)
                    .frame(minHeight: 60)
            }

            Section("備註") {
                TextEditor(text: $record.notes)
                    .frame(minHeight: 60)
            }
        }
        .navigationTitle("健康紀錄詳情")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OptionalDoubleField: View {
    let label: String
    @Binding var value: Double?
    @State private var text = ""

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("--", text: $text)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .onChange(of: text) { _, newValue in
                    value = Double(newValue)
                }
                .onAppear {
                    if let v = value { text = Formatters.formatNumber(v) }
                }
        }
    }
}

struct OptionalIntField: View {
    let label: String
    @Binding var value: Int?
    @State private var text = ""

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("--", text: $text)
                .multilineTextAlignment(.trailing)
                .keyboardType(.numberPad)
                .onChange(of: text) { _, newValue in
                    value = Int(newValue)
                }
                .onAppear {
                    if let v = value { text = "\(v)" }
                }
        }
    }
}

struct AddHealthRecordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var recordType: HealthRecordType = .checkup
    @State private var date = Date.now
    @State private var hospital = ""
    @State private var doctor = ""
    @State private var cost: Double = 0
    @State private var weight: String = ""
    @State private var height: String = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("基本資訊") {
                    TextField("標題", text: $title)
                    Picker("類型", selection: $recordType) {
                        ForEach(HealthRecordType.allCases) { t in
                            Label(t.displayName, systemImage: t.icon).tag(t)
                        }
                    }
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                    TextField("醫院/診所", text: $hospital)
                    TextField("醫師", text: $doctor)
                }

                Section("身體數據 (選填)") {
                    HStack {
                        Text("體重 (kg)")
                        Spacer()
                        TextField("--", text: $weight)
                            .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("身高 (cm)")
                        Spacer()
                        TextField("--", text: $height)
                            .multilineTextAlignment(.trailing).keyboardType(.decimalPad)
                    }
                }

                Section("備註") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 60)
                }
            }
            .navigationTitle("新增健康紀錄")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        let record = HealthRecord(
                            date: date, recordType: recordType.rawValue,
                            title: title, hospital: hospital,
                            doctor: doctor, cost: cost, notes: notes
                        )
                        record.weight = Double(weight)
                        record.height = Double(height)
                        modelContext.insert(record)
                        dismiss()
                    }
                }
            }
        }
    }
}
