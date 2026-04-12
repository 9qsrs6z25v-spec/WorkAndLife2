import Foundation
import SwiftData

/// 人生大事紀錄
@Model
final class LifeEvent {
    var id: UUID
    var title: String
    var eventDescription: String
    var date: Date
    var category: String // birth, education, career, marriage, travel, achievement, other
    var location: String
    var mood: Int // 1-5
    var photos: [Data]
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String = "",
        eventDescription: String = "",
        date: Date = .now,
        category: String = "other",
        location: String = "",
        mood: Int = 3,
        photos: [Data] = [],
        tags: [String] = []
    ) {
        self.id = UUID()
        self.title = title
        self.eventDescription = eventDescription
        self.date = date
        self.category = category
        self.location = location
        self.mood = mood
        self.photos = photos
        self.tags = tags
        self.createdAt = .now
        self.updatedAt = .now
    }
}

enum LifeEventCategory: String, CaseIterable, Identifiable {
    case birth = "birth"
    case education = "education"
    case career = "career"
    case marriage = "marriage"
    case travel = "travel"
    case achievement = "achievement"
    case family = "family"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .birth: return "出生"
        case .education: return "教育"
        case .career: return "職業"
        case .marriage: return "婚姻"
        case .travel: return "旅行"
        case .achievement: return "成就"
        case .family: return "家庭"
        case .other: return "其他"
        }
    }

    var icon: String {
        switch self {
        case .birth: return "star.fill"
        case .education: return "graduationcap.fill"
        case .career: return "briefcase.fill"
        case .marriage: return "heart.fill"
        case .travel: return "airplane"
        case .achievement: return "trophy.fill"
        case .family: return "figure.2.and.child"
        case .other: return "circle.fill"
        }
    }
}
