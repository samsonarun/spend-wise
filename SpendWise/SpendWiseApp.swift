import SwiftUI
import SwiftData

/// The entry point of the app.
@main
struct SpendWiseApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        // Creates the SwiftData database on the device and shares it with every view.
        // Saved expenses stay there after the app is closed or the phone restarts.
        .modelContainer(for: Expense.self)
    }
}
