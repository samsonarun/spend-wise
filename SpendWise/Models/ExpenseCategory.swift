import SwiftUI

/// The six categories an expense can belong to.
enum ExpenseCategory: String, CaseIterable, Identifiable {
    case food = "Food"
    case travel = "Travel"
    case shopping = "Shopping"
    case education = "Education"
    case entertainment = "Entertainment"
    case others = "Others"

    var id: String { rawValue }

    /// The name shown on screen.
    var title: String { rawValue }

    /// An SF Symbol (Apple's built-in icon set) for this category.
    var symbolName: String {
        switch self {
        case .food: return "fork.knife"
        case .travel: return "car.fill"
        case .shopping: return "bag.fill"
        case .education: return "book.fill"
        case .entertainment: return "film.fill"
        case .others: return "ellipsis.circle.fill"
        }
    }

    /// System colours adjust themselves for light and dark mode.
    var color: Color {
        switch self {
        case .food: return .orange
        case .travel: return .blue
        case .shopping: return .pink
        case .education: return .green
        case .entertainment: return .purple
        case .others: return .gray
        }
    }
}
