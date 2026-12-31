import SwiftUI
import SwiftData

/// The home screen: month total, today's spending, remaining budget and recent expenses.
struct DashboardView: View {
    let now: Date

    // @Query reads from SwiftData and redraws the view whenever the data changes.
    @Query(sort: [
        SortDescriptor(\Expense.date, order: .reverse),
        SortDescriptor(\Expense.createdAt, order: .reverse)
    ])
    private var expenses: [Expense]

    @AppStorage(BudgetStatus.storageKey) private var budgetMinor = 0
    @State private var isAddingExpense = false

    init(now: Date) {
        self.now = now
    }

    var body: some View {
        let calculator = ExpenseCalculator(expenses: expenses)
        let status = BudgetStatus(budgetMinor: budgetMinor, spentMinor: calculator.total(inMonthOf: now))

        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.spacing) {
                    monthCard(status)
                    WarningBanner(status: status)

                    // Side by side when there is room, stacked when text is very large.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Theme.spacing) { statCards(calculator, status) }
                        VStack(spacing: Theme.spacing) { statCards(calculator, status) }
                    }

                    recentCard

                    Button {
                        isAddingExpense = true
                    } label: {
                        Label("Add Expense", systemImage: "plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding(Theme.spacing)
            }
            .background(Theme.screenBackground)
            .navigationTitle("SpendWise")
            .sheet(isPresented: $isAddingExpense) {
                AddExpenseView()
            }
        }
    }

    private func monthCard(_ status: BudgetStatus) -> some View {
        CardView {
            Text("Spent in \(now.formatted(.dateTime.month(.wide).year()))")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(Money.format(status.spentMinor))
                .font(.largeTitle.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            if status.isSet {
                ProgressView(value: status.progress)
                    .tint(status.isExceeded ? .red : Color.accentColor)

                Text("of \(Money.format(status.budgetMinor)) budget")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func statCards(_ calculator: ExpenseCalculator, _ status: BudgetStatus) -> some View {
        StatCard(
            title: "Today",
            value: Money.format(calculator.total(onDayOf: now)),
            symbolName: "calendar"
        )
        StatCard(
            title: "Remaining",
            value: status.isSet ? Money.format(status.remainingMinor) : "Not set",
            symbolName: "wallet.pass",
            valueColor: status.isExceeded ? .red : .primary
        )
    }

    private var recentCard: some View {
        CardView {
            Text("Recent transactions")
                .font(.headline)

            if expenses.isEmpty {
                Text("No expenses yet. Tap Add Expense to record your first one.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(expenses.prefix(5)) { expense in
                    ExpenseRow(expense: expense)
                        .padding(.vertical, 2)
                }
            }
        }
    }
}
