import SwiftUI
import SwiftData
import Charts

/// Category breakdown for a chosen month and a six-month spending summary.
struct AnalysisView: View {
    let now: Date

    @Query private var expenses: [Expense]

    /// 0 is the current month, -1 the month before, and so on.
    @State private var monthOffset = 0

    init(now: Date) {
        self.now = now
    }

    private var selectedMonth: Date {
        Calendar.current.date(byAdding: .month, value: monthOffset, to: now) ?? now
    }

    var body: some View {
        let calculator = ExpenseCalculator(expenses: expenses)
        let categories = calculator.categoryTotals(inMonthOf: selectedMonth)
        let total = calculator.total(inMonthOf: selectedMonth)
        let months = calculator.monthlyTotals(count: 6, endingAt: selectedMonth)

        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.spacing) {
                    monthSelector
                    categoryCard(categories, total: total)
                    trendCard(months)
                    summaryCard(months)
                }
                .padding(Theme.spacing)
            }
            .background(Theme.screenBackground)
            .navigationTitle("Analysis")
        }
    }

    private var monthSelector: some View {
        HStack {
            Button {
                monthOffset -= 1
            } label: {
                Image(systemName: "chevron.left").frame(width: 44, height: 44)
            }
            .accessibilityLabel("Previous month")

            Spacer()

            Text(selectedMonth.formatted(.dateTime.month(.wide).year()))
                .font(.headline)

            Spacer()

            Button {
                monthOffset += 1
            } label: {
                Image(systemName: "chevron.right").frame(width: 44, height: 44)
            }
            .disabled(monthOffset >= 0)
            .accessibilityLabel("Next month")
        }
    }

    /// Donut chart followed by a list that also works as the chart's legend.
    private func categoryCard(_ categories: [CategoryTotal], total: Int) -> some View {
        CardView {
            Text("By category")
                .font(.headline)

            if categories.isEmpty {
                Text("No expenses in this month.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("Total: \(Money.format(total))")
                    .font(.title3.bold())

                Chart(categories) { item in
                    SectorMark(
                        angle: .value("Amount", Double(item.amountMinor) / 100),
                        innerRadius: .ratio(0.6),
                        angularInset: 1.5
                    )
                    .foregroundStyle(item.category.color)
                    .accessibilityLabel(item.category.title)
                    .accessibilityValue(Money.format(item.amountMinor))
                }
                .frame(height: 220)

                ForEach(categories) { item in
                    HStack(spacing: 12) {
                        CategoryIcon(category: item.category)
                        Text(item.category.title)
                        Spacer(minLength: Theme.smallSpacing)
                        VStack(alignment: .trailing) {
                            Text(Money.format(item.amountMinor))
                                .font(.body.weight(.semibold))
                            Text((Double(item.amountMinor) / Double(total))
                                .formatted(.percent.precision(.fractionLength(0))))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func trendCard(_ months: [MonthTotal]) -> some View {
        CardView {
            Text("Six-month trend")
                .font(.headline)

            Chart(months) { month in
                BarMark(
                    x: .value("Month", month.monthStart, unit: .month),
                    y: .value("Spent", Double(month.amountMinor) / 100)
                )
                .foregroundStyle(Color.accentColor)
                .cornerRadius(4)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated), centered: true)
                }
            }
            .frame(height: 200)
        }
    }

    private func summaryCard(_ months: [MonthTotal]) -> some View {
        CardView {
            Text("Monthly summary")
                .font(.headline)

            // Newest month first.
            ForEach(months.reversed()) { month in
                HStack {
                    Text(month.monthStart.formatted(.dateTime.month(.wide).year()))
                    Spacer()
                    Text(Money.format(month.amountMinor))
                        .monospacedDigit()
                }
                .font(.subheadline)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

#Preview {
    AnalysisView(now: Date())
        .modelContainer(PreviewData.container)
}
