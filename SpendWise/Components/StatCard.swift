import SwiftUI

/// A small card with a title and one large value, such as "Today".
struct StatCard: View {
    let title: String
    let value: String
    let symbolName: String
    var valueColor: Color = .primary

    var body: some View {
        CardView {
            Label(title, systemImage: symbolName)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.title2.bold())
                .foregroundStyle(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.5)   // shrinks long amounts on narrow iPhones
        }
        .accessibilityElement(children: .combine)
    }
}
