import SwiftUI
import SwiftData

struct AddLifeEventView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var description = ""
    @State private var date = Date.now
    @State private var category: LifeEventCategory = .other
    @State private var location = ""
    @State private var mood = 3
    @State private var tags: [String] = []

    var body: some View {
        NavigationStack {
            Form {
                Section("基本資訊") {
                    TextField("標題", text: $title)
                    Picker("類別", selection: $category) {
                        ForEach(LifeEventCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.icon).tag(cat)
                        }
                    }
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                    TextField("地點", text: $location)
                }

                Section("詳細描述") {
                    TextEditor(text: $description)
                        .frame(minHeight: 80)
                }

                Section("心情 (\(mood)/5)") {
                    HStack {
                        ForEach(1...5, id: \.self) { index in
                            Button {
                                mood = index
                            } label: {
                                Image(systemName: index <= mood ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                                    .font(.title2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("標籤") {
                    TagEditorView(tags: $tags)
                }
            }
            .navigationTitle("新增人生大事")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        save()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }

    private func save() {
        let event = LifeEvent(
            title: title,
            eventDescription: description,
            date: date,
            category: category.rawValue,
            location: location,
            mood: mood,
            tags: tags
        )
        modelContext.insert(event)
        dismiss()
    }
}

#Preview {
    AddLifeEventView()
        .modelContainer(DataContainer.create())
}
