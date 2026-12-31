import Foundation
import SwiftData

/// One transaction. `@Model` tells SwiftData to save objects of this class.
@Model
final class Expense {
    var name: String

    /// The amount in paise (₹12.50 is stored as 1250).
    /// Whole numbers avoid the rounding errors that decimals stored as `Double` can cause.
    var amountMinor: Int

    /// The category saved as text. Use `category` in the rest of the app.
    var categoryRaw: String

    /// The date of the transaction, chosen by the user.
    var date: Date

    /// When the record was created. Used to order expenses that share a date.
    var createdAt: Date

    init(name: String, amountMinor: Int, category: ExpenseCategory, date: Date) {
        self.name = name
        self.amountMinor = amountMinor
        self.categoryRaw = category.rawValue
        self.date = date
        self.createdAt = Date()
    }

    /// A type-safe view of `categoryRaw`. Unknown text falls back to `.others`.
    var category: ExpenseCategory {
        get { ExpenseCategory(rawValue: categoryRaw) ?? .others }
        set { categoryRaw = newValue.rawValue }
    }
}
