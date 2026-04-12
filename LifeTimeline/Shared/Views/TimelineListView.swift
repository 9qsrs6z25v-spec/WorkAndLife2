import SwiftUI
import SwiftData

struct TimelineListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LifeEvent.date, order: .reverse) private var events: [LifeEvent]
    @State private var showingAddSheet = false
    @State private var selectedCategory: LifeEventCategory?

    var filteredEvents: [LifeEvent] {
        if let cat = selectedCategory {
            return events.filter { $0.category == cat.rawValue }
        }
        return events
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 分類篩選
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "全部", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(LifeEventCategory.allCases) { cat in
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

                if filteredEvents.isEmpty {
                    ContentUnavailableView(
                        "尚無人生紀錄",
                        systemImage: "clock.badge.questionmark",
                        description: Text("點擊右上角 + 開始記錄你的人生大事")
                    )
                } else {
                    List {
                        ForEach(filteredEvents) { event in
                            NavigationLink(destination: LifeEventDetailView(event: event)) {
                                TimelineRow(event: event)
                            }
                        }
                        .onDelete(perform: deleteEvents)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("人生時間軸")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddLifeEventView()
            }
        }
    }

    private func deleteEvents(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredEvents[index])
        }
    }
}

struct TimelineRow: View {
    let event: LifeEvent

    var body: some View {
        HStack(spacing: 12) {
            let cat = LifeEventCategory(rawValue: event.category) ?? .other
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: cat.icon)
                    .foregroundColor(.blue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                Text(cat.displayName)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
                if !event.eventDescription.isEmpty {
                    Text(event.eventDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text(Formatters.shortDate.string(from: event.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
                if event.mood > 0 {
                    HStack(spacing: 2) {
                        ForEach(0..<event.mood, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.system(size: 8))
                                .foregroundColor(.yellow)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct FilterChip: View {
    let title: String
    var icon: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                }
                Text(title)
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.blue : Color(.systemGray5))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(16)
        }
    }
}

#Preview {
    TimelineListView()
        .modelContainer(DataContainer.create())
}
