import Foundation
import SwiftData

/// 汽車履歷
@Model
final class CarRecord {
    var id: UUID
    var brand: String
    var model: String
    var year: Int
    var licensePlate: String
    var color: String
    var purchaseDate: Date
    var purchasePrice: Double
    var currentMileage: Double
    var fuelType: String
    var status: String // owned, sold, scrapped
    var soldDate: Date?
    var soldPrice: Double?
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade)
    var maintenanceRecords: [CarMaintenance]

    init(
        brand: String = "",
        model: String = "",
        year: Int = 2024,
        licensePlate: String = "",
        color: String = "",
        purchaseDate: Date = .now,
        purchasePrice: Double = 0,
        currentMileage: Double = 0,
        fuelType: String = "gasoline",
        status: String = "owned",
        notes: String = ""
    ) {
        self.id = UUID()
        self.brand = brand
        self.model = model
        self.year = year
        self.licensePlate = licensePlate
        self.color = color
        self.purchaseDate = purchaseDate
        self.purchasePrice = purchasePrice
        self.currentMileage = currentMileage
        self.fuelType = fuelType
        self.status = status
        self.notes = notes
        self.maintenanceRecords = []
        self.createdAt = .now
        self.updatedAt = .now
    }
}

/// 汽車保養紀錄
@Model
final class CarMaintenance {
    var id: UUID
    var maintenanceType: String
    var date: Date
    var mileage: Double
    var cost: Double
    var shop: String
    var notes: String

    @Relationship(inverse: \CarRecord.maintenanceRecords)
    var car: CarRecord?

    init(
        maintenanceType: String = "",
        date: Date = .now,
        mileage: Double = 0,
        cost: Double = 0,
        shop: String = "",
        notes: String = ""
    ) {
        self.id = UUID()
        self.maintenanceType = maintenanceType
        self.date = date
        self.mileage = mileage
        self.cost = cost
        self.shop = shop
        self.notes = notes
    }
}

enum FuelType: String, CaseIterable, Identifiable {
    case gasoline = "gasoline"
    case diesel = "diesel"
    case electric = "electric"
    case hybrid = "hybrid"
    case pluginHybrid = "plugin_hybrid"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .gasoline: return "汽油"
        case .diesel: return "柴油"
        case .electric: return "電動"
        case .hybrid: return "油電混合"
        case .pluginHybrid: return "插電式混合"
        }
    }
}

enum MaintenanceType: String, CaseIterable, Identifiable {
    case oilChange = "oil_change"
    case tireRotation = "tire_rotation"
    case brakeService = "brake_service"
    case airFilter = "air_filter"
    case battery = "battery"
    case inspection = "inspection"
    case insurance = "insurance"
    case tax = "tax"
    case wash = "wash"
    case accident = "accident"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .oilChange: return "換機油"
        case .tireRotation: return "輪胎"
        case .brakeService: return "煞車"
        case .airFilter: return "空氣濾芯"
        case .battery: return "電瓶"
        case .inspection: return "驗車"
        case .insurance: return "保險"
        case .tax: return "稅金"
        case .wash: return "洗車"
        case .accident: return "事故維修"
        case .other: return "其他"
        }
    }
}
