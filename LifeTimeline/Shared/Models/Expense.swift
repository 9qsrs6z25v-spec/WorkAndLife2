import Foundation
import SwiftData

/// 消費紀錄
@Model
final class Expense {
    var id: UUID
    var title: String
    var amount: Double
    var currency: String
    var category: String
    var date: Date
    var note: String
    var paymentMethod: String
    var isRecurring: Bool
    var recurringInterval: String // monthly, yearly, weekly
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String = "",
        amount: Double = 0,
        currency: String = "TWD",
        category: String = "other",
        date: Date = .now,
        note: String = "",
        paymentMethod: String = "cash",
        isRecurring: Bool = false,
        recurringInterval: String = "monthly",
        tags: [String] = []
    ) {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.currency = currency
        self.category = category
        self.date = date
        self.note = note
        self.paymentMethod = paymentMethod
        self.isRecurring = isRecurring
        self.recurringInterval = recurringInterval
        self.tags = tags
        self.createdAt = .now
        self.updatedAt = .now
    }
}

enum ExpenseCategory: String, CaseIterable, Identifiable {
    case food = "food"
    case transport = "transport"
    case housing = "housing"
    case entertainment = "entertainment"
    case shopping = "shopping"
    case medical = "medical"
    case education = "education"
    case insurance = "insurance"
    case utilities = "utilities"
    case subscription = "subscription"
    case income = "income"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .food: return "飲食"
        case .transport: return "交通"
        case .housing: return "居住"
        case .entertainment: return "娛樂"
        case .shopping: return "購物"
        case .medical: return "醫療"
        case .education: return "教育"
        case .insurance: return "保險"
        case .utilities: return "水電"
        case .subscription: return "訂閱"
        case .income: return "收入"
        case .other: return "其他"
        }
    }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .housing: return "house.fill"
        case .entertainment: return "gamecontroller.fill"
        case .shopping: return "bag.fill"
        case .medical: return "cross.case.fill"
        case .education: return "book.fill"
        case .insurance: return "shield.fill"
        case .utilities: return "bolt.fill"
        case .subscription: return "repeat"
        case .income: return "dollarsign.circle.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

enum PaymentMethod: String, CaseIterable, Identifiable {
    case cash = "cash"
    case creditCard = "credit_card"
    case debitCard = "debit_card"
    case bankTransfer = "bank_transfer"
    case mobilePay = "mobile_pay"
    case linePay = "line_pay"
    case applePay = "apple_pay"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cash: return "現金"
        case .creditCard: return "信用卡"
        case .debitCard: return "簽帳卡"
        case .bankTransfer: return "銀行轉帳"
        case .mobilePay: return "行動支付"
        case .linePay: return "Line Pay"
        case .applePay: return "Apple Pay"
        case .other: return "其他"
        }
    }
}
