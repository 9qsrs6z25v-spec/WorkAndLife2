import Foundation
import SwiftData

/// 財富紀錄 - 資產淨值快照
@Model
final class WealthRecord {
    var id: UUID
    var date: Date
    var totalAssets: Double
    var totalLiabilities: Double
    var netWorth: Double

    // 資產類別
    var cashAndDeposits: Double
    var stocksValue: Double
    var realEstateValue: Double
    var insuranceValue: Double
    var otherInvestments: Double
    var vehiclesValue: Double

    // 負債類別
    var mortgageBalance: Double
    var carLoanBalance: Double
    var creditCardDebt: Double
    var otherLoans: Double

    // 收支
    var monthlyIncome: Double
    var monthlyExpense: Double
    var monthlySavings: Double

    var notes: String
    var createdAt: Date
    var updatedAt: Date

    init(
        date: Date = .now,
        cashAndDeposits: Double = 0,
        stocksValue: Double = 0,
        realEstateValue: Double = 0,
        insuranceValue: Double = 0,
        otherInvestments: Double = 0,
        vehiclesValue: Double = 0,
        mortgageBalance: Double = 0,
        carLoanBalance: Double = 0,
        creditCardDebt: Double = 0,
        otherLoans: Double = 0,
        monthlyIncome: Double = 0,
        monthlyExpense: Double = 0,
        notes: String = ""
    ) {
        self.id = UUID()
        self.date = date
        self.cashAndDeposits = cashAndDeposits
        self.stocksValue = stocksValue
        self.realEstateValue = realEstateValue
        self.insuranceValue = insuranceValue
        self.otherInvestments = otherInvestments
        self.vehiclesValue = vehiclesValue
        self.mortgageBalance = mortgageBalance
        self.carLoanBalance = carLoanBalance
        self.creditCardDebt = creditCardDebt
        self.otherLoans = otherLoans
        self.monthlyIncome = monthlyIncome
        self.monthlyExpense = monthlyExpense
        self.monthlySavings = monthlyIncome - monthlyExpense

        self.totalAssets = cashAndDeposits + stocksValue + realEstateValue + insuranceValue + otherInvestments + vehiclesValue
        self.totalLiabilities = mortgageBalance + carLoanBalance + creditCardDebt + otherLoans
        self.netWorth = self.totalAssets - self.totalLiabilities

        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}
