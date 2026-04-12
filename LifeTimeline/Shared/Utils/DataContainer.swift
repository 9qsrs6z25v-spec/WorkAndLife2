import SwiftData
import Foundation

enum DataContainer {
    static func create() -> ModelContainer {
        let schema = Schema([
            LifeEvent.self,
            Expense.self,
            CarRecord.self,
            CarMaintenance.self,
            RealEstate.self,
            HealthRecord.self,
            StockRecord.self,
            WealthRecord.self
        ])

        let config = ModelConfiguration(
            "LifeTimeline",
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .automatic
        )

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
