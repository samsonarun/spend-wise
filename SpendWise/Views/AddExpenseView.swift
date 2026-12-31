import SwiftUI
import SwiftData

/// A form for entering a new expense, shown as a sheet.
struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var amountText = ""
    @State private var category = ExpenseCategory.food
    @State private var date = Date()
    @State private var errorMessage = ""
    @State private var isShowingError = false
    @FocusState private var isTyping: Bool

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The amount in paise, or nil while the input is not a positive number.
    private var amountMinor: Int? {
        guard let value = Money.parse(amountText), value > 0 else { return nil }
        return value
    }

    private var canSave: Bool {
        !trimmedName.isEmpty && amountMinor != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Expense name", text: $name)
                        .focused($isTyping)

                    TextField("Amount (₹)", text: $amountText)
                        .keyboardType(.decimalPad)
                        .focused($isTyping)

                    if !amountText.isEmpty && amountMinor == nil {
                        Text("Enter an amount above zero, for example 250 or 99.50.")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Picker("Category", selection: $category) {
                        ForEach(ExpenseCategory.allCases) { item in
                            Label(item.title, systemImage: item.symbolName).tag(item)
                        }
                    }

                    // Future dates are not allowed: this app records money already spent.
                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isTyping = false }
                }
            }
            .alert("Could not save", isPresented: $isShowingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    /// Checks the input, stores the expense and closes the sheet.
    private func save() {
        guard !trimmedName.isEmpty, let amountMinor else { return }

        let expense = Expense(name: trimmedName, amountMinor: amountMinor, category: category, date: date)
        modelContext.insert(expense)

        do {
            try modelContext.save()   // write to disk immediately
            dismiss()
        } catch {
            modelContext.rollback()
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }
}

#Preview {
    AddExpenseView()
        .modelContainer(PreviewData.container)
}
