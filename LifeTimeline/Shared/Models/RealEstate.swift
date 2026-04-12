import Foundation
import SwiftData

/// 房地產紀錄
@Model
final class RealEstate {
    var id: UUID
    var name: String
    var propertyType: String // apartment, house, land, commercial, parking
    var address: String
    var area: Double // 坪數
    var purchaseDate: Date
    var purchasePrice: Double
    var currentValue: Double
    var mortgageBank: String
    var mortgageAmount: Double
    var mortgageRate: Double
    var mortgageYears: Int
    var monthlyPayment: Double
    var rentalIncome: Double
    var status: String // owned, rented_out, sold, mortgage
    var soldDate: Date?
    var soldPrice: Double?
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    init(
        name: String = "",
        propertyType: String = "apartment",
        address: String = "",
        area: Double = 0,
        purchaseDate: Date = .now,
        purchasePrice: Double = 0,
        currentValue: Double = 0,
        mortgageBank: String = "",
        mortgageAmount: Double = 0,
        mortgageRate: Double = 0,
        mortgageYears: Int = 20,
        monthlyPayment: Double = 0,
        rentalIncome: Double = 0,
        status: String = "owned",
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.propertyType = propertyType
        self.address = address
        self.area = area
        self.purchaseDate = purchaseDate
        self.purchasePrice = purchasePrice
        self.currentValue = currentValue
        self.mortgageBank = mortgageBank
        self.mortgageAmount = mortgageAmount
        self.mortgageRate = mortgageRate
        self.mortgageYears = mortgageYears
        self.monthlyPayment = monthlyPayment
        self.rentalIncome = rentalIncome
        self.status = status
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}

enum PropertyType: String, CaseIterable, Identifiable {
    case apartment = "apartment"
    case house = "house"
    case land = "land"
    case commercial = "commercial"
    case parking = "parking"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .apartment: return "公寓/大樓"
        case .house: return "透天厝"
        case .land: return "土地"
        case .commercial: return "商用不動產"
        case .parking: return "車位"
        }
    }

    var icon: String {
        switch self {
        case .apartment: return "building.2.fill"
        case .house: return "house.fill"
        case .land: return "map.fill"
        case .commercial: return "storefront.fill"
        case .parking: return "car.fill"
        }
    }
}
