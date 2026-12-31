import SwiftUI

/// Warns when spending is close to, or over, the monthly budget.
/// Shows nothing while spending is comfortably within budget.
struct WarningBanner: View {
    let status: BudgetStatus

    var body: some View {
        if status.isExceeded {
            banner(
                "Budget exceeded by \(Money.format(-status.remainingMinor))",
                symbolName: "exclamationmark.triangle.fill",
                color: .red
            )
        } else if status.isNearLimit {
            banner(
                "You have used 80% or more of this month's budget",
                symbolName: "exclamationmark.circle.fill",
                color: .orange
            )
        }
    }

    private func banner(_ message: String, symbolName: String, color: Color) -> some View {
        Label {
            Text(message).font(.subheadline.weight(.semibold))
        } icon: {
            Image(systemName: symbolName).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.spacing)
        .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
        .accessibilityElement(children: .combine)
    }
}
