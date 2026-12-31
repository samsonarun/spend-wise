import Foundation

/// Compares this month's spending with the monthly budget.
struct BudgetStatus {
    /// The key under which the budget is saved in UserDefaults.
    static let storageKey = "monthlyBudgetMinor"

    /// Zero means that no budget has been set.
    let budgetMinor: Int
    let spentMinor: Int

    var isSet: Bool { budgetMinor > 0 }

    /// Negative when the budget has been exceeded.
    var remainingMinor: Int { budgetMinor - spentMinor }

    var isExceeded: Bool { isSet && spentMinor > budgetMinor }

    /// True from 80% of the budget up to and including 100%.
    var isNearLimit: Bool {
        isSet && !isExceeded && spentMinor * 5 >= budgetMinor * 4
    }

    /// Share of the budget used, limited to 0...1 for progress bars.
    var progress: Double {
        guard isSet else { return 0 }
        return min(Double(spentMinor) / Double(budgetMinor), 1)
    }
}
