import Foundation

/// The total spent in one category.
struct CategoryTotal: Identifiable {
    let category: ExpenseCategory
    let amountMinor: Int
    var id: String { category.id }
}

/// The total spent in one calendar month.
struct MonthTotal: Identifiable {
    let monthStart: Date
    let amountMinor: Int
    var id: Date { monthStart }
}

/// All the adding up lives here, away from the screens, so that it can be unit tested.
struct ExpenseCalculator {
    let expenses: [Expense]
    var calendar: Calendar = .current

    /// Expenses that fall in the same month and year as `date`.
    func expenses(inMonthOf date: Date) -> [Expense] {
        expenses.filter { calendar.isDate($0.date, equalTo: date, toGranularity: .month) }
    }

    func total(inMonthOf date: Date) -> Int {
        sum(expenses(inMonthOf: date))
    }

    func total(onDayOf date: Date) -> Int {
        sum(expenses.filter { calendar.isDate($0.date, inSameDayAs: date) })
    }

    /// Totals for each category used in the month, largest first.
    func categoryTotals(inMonthOf date: Date) -> [CategoryTotal] {
        let grouped = Dictionary(grouping: expenses(inMonthOf: date), by: { $0.category })
        return grouped
            .map { CategoryTotal(category: $0.key, amountMinor: sum($0.value)) }
            .sorted {
                // Ties are ordered by name so the list does not jump around.
                $0.amountMinor == $1.amountMinor
                    ? $0.category.title < $1.category.title
                    : $0.amountMinor > $1.amountMinor
            }
    }

    /// Totals for `count` months ending with the month of `date`, oldest first.
    /// Months without expenses are included with a total of zero.
    func monthlyTotals(count: Int, endingAt date: Date) -> [MonthTotal] {
        guard let lastMonth = calendar.dateInterval(of: .month, for: date)?.start else { return [] }

        return (0..<count).reversed().compactMap { monthsBack in
            guard let start = calendar.date(byAdding: .month, value: -monthsBack, to: lastMonth) else {
                return nil
            }
            return MonthTotal(monthStart: start, amountMinor: total(inMonthOf: start))
        }
    }

    private func sum(_ list: [Expense]) -> Int {
        list.reduce(0) { $0 + $1.amountMinor }
    }
}
