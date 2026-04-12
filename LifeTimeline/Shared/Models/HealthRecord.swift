import Foundation
import SwiftData

/// 健康紀錄
@Model
final class HealthRecord {
    var id: UUID
    var date: Date
    var recordType: String
    var title: String
    var recordDescription: String
    var hospital: String
    var doctor: String
    var cost: Double

    // 身體數據
    var weight: Double?
    var height: Double?
    var bloodPressureSystolic: Int?
    var bloodPressureDiastolic: Int?
    var heartRate: Int?
    var bloodSugar: Double?
    var bodyFat: Double?
    var bmi: Double?

    // 體檢結果
    var labResults: String
    var medications: [String]
    var allergies: [String]
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    init(
        date: Date = .now,
        recordType: String = "checkup",
        title: String = "",
        recordDescription: String = "",
        hospital: String = "",
        doctor: String = "",
        cost: Double = 0,
        notes: String = ""
    ) {
        self.id = UUID()
        self.date = date
        self.recordType = recordType
        self.title = title
        self.recordDescription = recordDescription
        self.hospital = hospital
        self.doctor = doctor
        self.cost = cost
        self.labResults = ""
        self.medications = []
        self.allergies = []
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}

enum HealthRecordType: String, CaseIterable, Identifiable {
    case checkup = "checkup"
    case visit = "visit"
    case surgery = "surgery"
    case dental = "dental"
    case eye = "eye"
    case vaccination = "vaccination"
    case bodyMetrics = "body_metrics"
    case mentalHealth = "mental_health"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .checkup: return "健康檢查"
        case .visit: return "門診"
        case .surgery: return "手術"
        case .dental: return "牙科"
        case .eye: return "眼科"
        case .vaccination: return "疫苗"
        case .bodyMetrics: return "身體數據"
        case .mentalHealth: return "心理健康"
        case .other: return "其他"
        }
    }

    var icon: String {
        switch self {
        case .checkup: return "stethoscope"
        case .visit: return "cross.case.fill"
        case .surgery: return "bandage.fill"
        case .dental: return "mouth.fill"
        case .eye: return "eye.fill"
        case .vaccination: return "syringe.fill"
        case .bodyMetrics: return "figure.run"
        case .mentalHealth: return "brain.head.profile"
        case .other: return "heart.text.square.fill"
        }
    }
}
