import Foundation

/// Converts between what the user sees ("₹1,250.50") and what is stored (125050 paise).
enum Money {
    /// Change these two values to use another currency that has two decimal places.
    static let currencyCode = "INR"
    static let displayLocale = Locale(identifier: "en_IN")

    /// Formats paise as a currency string.
    static func format(_ minor: Int) -> String {
        (Decimal(minor) / 100).formatted(
            .currency(code: currencyCode).locale(displayLocale)
        )
    }

    /// Turns text typed by the user into paise.
    /// Returns nil for anything that is not a plain number with at most two decimals.
    static func parse(_ text: String, locale: Locale = .current) -> Int? {
        let separator = locale.decimalSeparator ?? "."
        let cleaned = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: separator, with: ".")

        let parts = cleaned.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count <= 2 else { return nil }

        let whole = String(parts[0])
        let fraction = parts.count == 2 ? String(parts[1]) : ""

        let digits = "0123456789"
        guard !(whole.isEmpty && fraction.isEmpty),
              whole.count <= 9,               // keeps totals far away from overflow
              fraction.count <= 2,
              (whole + fraction).allSatisfy({ digits.contains($0) })
        else { return nil }

        let paddedFraction = fraction + String(repeating: "0", count: 2 - fraction.count)
        return (Int(whole) ?? 0) * 100 + (Int(paddedFraction) ?? 0)
    }

    /// Plain text for pre-filling an input field, for example "5000" or "99.50".
    static func inputText(_ minor: Int, locale: Locale = .current) -> String {
        let whole = minor / 100
        let fraction = minor % 100
        if fraction == 0 { return String(whole) }
        let separator = locale.decimalSeparator ?? "."
        let paddedFraction = fraction < 10 ? "0\(fraction)" : "\(fraction)"
        return "\(whole)\(separator)\(paddedFraction)"
    }
}
