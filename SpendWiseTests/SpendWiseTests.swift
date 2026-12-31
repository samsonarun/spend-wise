import XCTest
import SwiftData
@testable import SpendWise

@MainActor
final class SpendWiseTests: XCTestCase {

    /// A fixed calendar so that results do not depend on the Mac's settings.
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Kolkata")!
        return calendar
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private func expense(_ amountMinor: Int, _ category: ExpenseCategory, on date: Date) -> Expense {
        Expense(name: "Test", amountMinor: amountMinor, category: category, date: date)
    }

    // MARK: - Reading amounts

    func testParsingValidAmounts() {
        let locale = Locale(identifier: "en_IN")
        XCTAssertEqual(Money.parse("250", locale: locale), 25000)
        XCTAssertEqual(Money.parse("99.5", locale: locale), 9950)
        XCTAssertEqual(Money.parse("0.05", locale: locale), 5)
        XCTAssertEqual(Money.parse(" 12.34 ", locale: locale), 1234)
    }

    func testParsingRejectsInvalidAmounts() {
        let locale = Locale(identifier: "en_IN")
        for text in ["", ".", "abc", "-5", "1.234", "1.2.3", "1,000", "1234567890"] {
            XCTAssertNil(Money.parse(text, locale: locale), "Should reject \(text)")
        }
    }

    func testParsingCommaDecimalSeparator() {
        XCTAssertEqual(Money.parse("12,50", locale: Locale(identifier: "de_DE")), 1250)
    }

    // MARK: - Totals

    func testMonthAndDayTotalsAcrossYearBoundary() {
        let calculator = ExpenseCalculator(
            expenses: [
                expense(100, .food, on: day(2026, 12, 31)),
                expense(200, .travel, on: day(2026, 12, 1)),
                expense(400, .food, on: day(2027, 1, 1)),
                expense(800, .food, on: day(2025, 12, 31))
            ],
            calendar: calendar
        )
        XCTAssertEqual(calculator.total(inMonthOf: day(2026, 12, 15)), 300)
        XCTAssertEqual(calculator.total(onDayOf: day(2026, 12, 31)), 100)
        XCTAssertEqual(calculator.total(inMonthOf: day(2027, 1, 20)), 400)
    }

    func testCategoryTotalsAreGroupedAndSorted() {
        let calculator = ExpenseCalculator(
            expenses: [
                expense(100, .food, on: day(2026, 6, 1)),
                expense(500, .travel, on: day(2026, 6, 2)),
                expense(150, .food, on: day(2026, 6, 3))
            ],
            calendar: calendar
        )
        let totals = calculator.categoryTotals(inMonthOf: day(2026, 6, 10))
        XCTAssertEqual(totals.map(\.category), [.travel, .food])
        XCTAssertEqual(totals.map(\.amountMinor), [500, 250])
    }

    func testMonthlyTotalsIncludeEmptyMonths() {
        let calculator = ExpenseCalculator(
            expenses: [expense(700, .others, on: day(2026, 11, 5))],
            calendar: calendar
        )
        let months = calculator.monthlyTotals(count: 3, endingAt: day(2027, 1, 10))
        XCTAssertEqual(months.map(\.amountMinor), [700, 0, 0])
    }

    // MARK: - Budget

    func testBudgetStates() {
        let notSet = BudgetStatus(budgetMinor: 0, spentMinor: 500)
        XCTAssertFalse(notSet.isSet)
        XCTAssertFalse(notSet.isExceeded)

        let near = BudgetStatus(budgetMinor: 1000, spentMinor: 800)
        XCTAssertTrue(near.isNearLimit)

        let exact = BudgetStatus(budgetMinor: 1000, spentMinor: 1000)
        XCTAssertFalse(exact.isExceeded)
        XCTAssertEqual(exact.remainingMinor, 0)

        let over = BudgetStatus(budgetMinor: 1000, spentMinor: 1001)
        XCTAssertTrue(over.isExceeded)
        XCTAssertEqual(over.remainingMinor, -1)
        XCTAssertEqual(over.progress, 1)
    }

    // MARK: - Storage

    /// Saves to a real file, opens the file again and checks that the data is there.
    /// Then deletes the record and checks that the deletion was saved too.
    func testExpenseSurvivesReopeningTheDatabase() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("test.store")

        func openContainer() throws -> ModelContainer {
            try ModelContainer(for: Expense.self, configurations: ModelConfiguration(url: url))
        }

        do {
            let container = try openContainer()
            let context = ModelContext(container)
            context.insert(Expense(name: "Notebook", amountMinor: 4500, category: .education, date: day(2026, 3, 4)))
            try context.save()
        }

        do {
            let container = try openContainer()
            let context = ModelContext(container)
            let saved = try context.fetch(FetchDescriptor<Expense>())
            XCTAssertEqual(saved.count, 1)
            XCTAssertEqual(saved.first?.name, "Notebook")
            XCTAssertEqual(saved.first?.amountMinor, 4500)
            XCTAssertEqual(saved.first?.category, .education)

            saved.forEach { context.delete($0) }
            try context.save()
        }

        let container = try openContainer()
        let context = ModelContext(container)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Expense>()), 0)
    }
}
