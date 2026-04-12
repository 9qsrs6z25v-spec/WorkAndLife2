import SwiftUI
import SwiftData

struct LifeEventDetailView: View {
    @Bindable var event: LifeEvent
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("基本資訊") {
                TextField("標題", text: $event.title)

                Picker("類別", selection: $event.category) {
                    ForEach(LifeEventCategory.allCases) { cat in
                        Text(cat.displayName).tag(cat.rawValue)
                    }
                }

                DatePicker("日期", selection: $event.date, displayedComponents: .date)

                TextField("地點", text: $event.location)
            }

            Section("詳細描述") {
                TextEditor(text: $event.eventDescription)
                    .frame(minHeight: 100)
            }

            Section("心情 (\(event.mood)/5)") {
                HStack {
                    ForEach(1...5, id: \.self) { index in
                        Button {
                            event.mood = index
                        } label: {
                            Image(systemName: index <= event.mood ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                                .font(.title2)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Section("標籤") {
                TagEditorView(tags: $event.tags)
            }
        }
        .navigationTitle("編輯事件")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: event.title) { _, _ in event.updatedAt = .now }
    }
}

struct TagEditorView: View {
    @Binding var tags: [String]
    @State private var newTag = ""

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                HStack(spacing: 4) {
                    Text(tag)
                        .font(.caption)
                    Button {
                        tags.removeAll { $0 == tag }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
        }

        HStack {
            TextField("新增標籤", text: $newTag)
            Button("加入") {
                let trimmed = newTag.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty && !tags.contains(trimmed) {
                    tags.append(trimmed)
                    newTag = ""
                }
            }
            .disabled(newTag.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
