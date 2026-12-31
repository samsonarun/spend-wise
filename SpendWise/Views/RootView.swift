import SwiftUI
import Combine

/// The tab bar that holds the four main screens.
struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase

    /// "Now" is kept here so that "today" and "this month" refresh
    /// when the date changes while the app is open or in the background.
    @State private var now = Date()

    var body: some View {
        TabView {
            DashboardView(now: now)
                .tabItem { Label("Dashboard", systemImage: "house.fill") }

            HistoryView()
                .tabItem { Label("History", systemImage: "list.bullet") }

            AnalysisView(now: now)
                .tabItem { Label("Analysis", systemImage: "chart.pie.fill") }

            BudgetView(now: now)
                .tabItem { Label("Budget", systemImage: "indianrupeesign.circle.fill") }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { now = Date() }
        }
        .onReceive(
            NotificationCenter.default
                .publisher(for: .NSCalendarDayChanged)
                .receive(on: DispatchQueue.main)
        ) { _ in
            now = Date()
        }
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
