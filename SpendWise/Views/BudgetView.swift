import SwiftUI
import SwiftData

/// Set the monthly budget and compare it with what has been spent.
struct BudgetView: View {
    let now: Date

    @Query private var expenses: [Expense]

    // A single number is a setting, so UserDefaults (through @AppStorage) is enough.
    @AppStorage(BudgetStatus.storageKey) private var budgetMinor = 0

    @State private var budgetText = ""
    @State private var isConfirmingRemoval = false
    @FocusState private var isTyping: Bool

    init(now: Date) {
        self.now = now
    }

    private var enteredMinor: Int? {
        guard let value = Money.parse(budgetText), value > 0 else { return nil }
        return value
    }

    var body: some View {
        let spent = ExpenseCalculator(expenses: expenses).total(inMonthOf: now)
        let status = BudgetStatus(budgetMinor: budgetMinor, spentMinor: spent)

        NavigationStack {
            Form {
                Section(now.formatted(.dateTime.month(.wide).year())) {
                    LabeledContent("Budget", value: status.isSet ? Money.format(budgetMinor) : "Not set")
                    LabeledContent("Spent", value: Money.format(spent))

                    if status.isSet {
                        LabeledContent("Remaining", value: Money.format(status.remainingMinor))
                            .foregroundStyle(status.isExceeded ? Color.red : Color.primary)
                        ProgressView(value: status.progress)
                            .tint(status.isExceeded ? .red : Color.accentColor)
                    }
                }

                if status.isExceeded || status.isNearLimit {
                    Section {
                        WarningBanner(status: status)
                            .listRowInsets(EdgeInsets())
                    }
                }

                Section {
                    TextField("Monthly budget (₹)", text: $budgetText)
                        .keyboardType(.decimalPad)
                        .focused($isTyping)

                    Button("Save Budget") {
                        if let enteredMinor {
                            budgetMinor = enteredMinor
                            isTyping = false
                        }
                    }
                    .disabled(enteredMinor == nil || enteredMinor == budgetMinor)

                    if status.isSet {
                        Button("Remove Budget", role: .destructive) {
                            isConfirmingRemoval = true
                        }
                    }
                } header: {
                    Text("Set budget")
                } footer: {
                    Text("The same budget applies to every month until you change it.")
                }
            }
            .navigationTitle("Budget")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isTyping = false }
                }
            }
            .onAppear {
                if budgetMinor > 0 { budgetText = Money.inputText(budgetMinor) }
            }
            .confirmationDialog(
                "Remove the monthly budget?",
                isPresented: $isConfirmingRemoval,
                titleVisibility: .visible
            ) {
                Button("Remove Budget", role: .destructive) {
                    budgetMinor = 0
                    budgetText = ""
                }
            }
        }
    }
}

#Preview {
    BudgetView(now: Date())
        .modelContainer(PreviewData.container)
}
