import SwiftUI
import SwiftData

/// Every recorded expense, newest first. Swipe a row to the left to delete it.
struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: [
        SortDescriptor(\Expense.date, order: .reverse),
        SortDescriptor(\Expense.createdAt, order: .reverse)
    ])
    private var expenses: [Expense]

    @State private var isAddingExpense = false
    @State private var errorMessage = ""
    @State private var isShowingError = false

    var body: some View {
        NavigationStack {
            Group {
                if expenses.isEmpty {
                    ContentUnavailableView(
                        "No Transactions",
                        systemImage: "tray",
                        description: Text("Expenses you add will appear here.")
                    )
                } else {
                    List {
                        ForEach(expenses) { expense in
                            ExpenseRow(expense: expense)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !expenses.isEmpty { EditButton() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isAddingExpense = true
                    } label: {
                        Label("Add Expense", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isAddingExpense) {
                AddExpenseView()
            }
            .alert("Could not delete", isPresented: $isShowingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    /// Removes the swiped rows from the database.
    private func delete(at offsets: IndexSet) {
        // Pick out the objects first, because positions change once deleting starts.
        let selected = offsets.map { expenses[$0] }
        selected.forEach { modelContext.delete($0) }

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }
}

#Preview {
    HistoryView()
        .modelContainer(PreviewData.container)
}
