import Foundation
import SwiftData

/// Sample data used only by Xcode's previews. It is kept in memory and is
/// never written to the app's real database.
@MainActor
enum PreviewData {
    static let container: ModelContainer = {
        do {
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: Expense.self, configurations: configuration)

            let samples = [
                Expense(name: "Canteen lunch", amountMinor: 12000, category: .food, date: Date()),
                Expense(name: "Bus pass", amountMinor: 45000, category: .travel, date: Date()),
                Expense(name: "Reference book", amountMinor: 62500, category: .education, date: Date())
            ]
            samples.forEach { container.mainContext.insert($0) }
            return container
        } catch {
            fatalError("Could not create the preview database: \(error)")
        }
    }()
}
