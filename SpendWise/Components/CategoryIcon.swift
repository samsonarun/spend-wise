import SwiftUI

/// The coloured circle with the category symbol.
struct CategoryIcon: View {
    let category: ExpenseCategory

    var body: some View {
        Image(systemName: category.symbolName)
            .font(.body)
            .foregroundStyle(category.color)
            .frame(width: 40, height: 40)
            .background(category.color.opacity(0.15), in: Circle())
            .accessibilityHidden(true)
    }
}
