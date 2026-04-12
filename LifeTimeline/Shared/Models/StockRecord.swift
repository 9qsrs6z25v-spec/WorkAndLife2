import Foundation
import SwiftData

/// 股票投資紀錄
@Model
final class StockRecord {
    var id: UUID
    var stockCode: String
    var stockName: String
    var market: String // TWSE, TPEX, NYSE, NASDAQ
    var transactionType: String // buy, sell, dividend
    var shares: Double
    var pricePerShare: Double
    var totalAmount: Double
    var fee: Double
    var tax: Double
    var date: Date
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    init(
        stockCode: String = "",
        stockName: String = "",
        market: String = "TWSE",
        transactionType: String = "buy",
        shares: Double = 0,
        pricePerShare: Double = 0,
        totalAmount: Double = 0,
        fee: Double = 0,
        tax: Double = 0,
        date: Date = .now,
        notes: String = ""
    ) {
        self.id = UUID()
        self.stockCode = stockCode
        self.stockName = stockName
        self.market = market
        self.transactionType = transactionType
        self.shares = shares
        self.pricePerShare = pricePerShare
        self.totalAmount = totalAmount
        self.fee = fee
        self.tax = tax
        self.date = date
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}

enum StockMarket: String, CaseIterable, Identifiable {
    case twse = "TWSE"
    case tpex = "TPEX"
    case nyse = "NYSE"
    case nasdaq = "NASDAQ"
    case hkex = "HKEX"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .twse: return "台灣證交所"
        case .tpex: return "台灣櫃買中心"
        case .nyse: return "紐約證交所"
        case .nasdaq: return "那斯達克"
        case .hkex: return "港交所"
        }
    }
}

enum TransactionType: String, CaseIterable, Identifiable {
    case buy = "buy"
    case sell = "sell"
    case dividend = "dividend"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .buy: return "買入"
        case .sell: return "賣出"
        case .dividend: return "股利"
        }
    }

    var icon: String {
        switch self {
        case .buy: return "arrow.down.circle.fill"
        case .sell: return "arrow.up.circle.fill"
        case .dividend: return "banknote.fill"
        }
    }
}
