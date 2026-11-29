import SwiftUI

/// Display category inferred from a transaction's merchant and sign. Pure; not stored.
enum TxCategory: String, CaseIterable, Identifiable {
    case groceries
    case transport
    case foodDrink
    case shopping
    case entertainment
    case bills
    case income
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .groceries: return "Groceries"
        case .transport: return "Transport"
        case .foodDrink: return "Food & drink"
        case .shopping: return "Shopping"
        case .entertainment: return "Entertainment"
        case .bills: return "Bills"
        case .income: return "Income"
        case .other: return "Other"
        }
    }

    var symbol: String {
        switch self {
        case .groceries: return "cart.fill"
        case .transport: return "tram.fill"
        case .foodDrink: return "cup.and.saucer.fill"
        case .shopping: return "bag.fill"
        case .entertainment: return "play.tv.fill"
        case .bills: return "bolt.fill"
        case .income: return "arrow.down.left"
        case .other: return "wand.and.stars"
        }
    }

    /// Muted per-category tint (the UI chrome keeps the single accent).
    var tint: Color {
        switch self {
        case .groceries: return Color(red: 0.47, green: 0.80, blue: 0.52)
        case .transport: return Color(red: 0.42, green: 0.68, blue: 0.96)
        case .foodDrink: return Color(red: 0.96, green: 0.58, blue: 0.42)
        case .shopping: return Color(red: 0.96, green: 0.74, blue: 0.44)
        case .entertainment: return Color(red: 0.64, green: 0.55, blue: 0.98)
        case .bills: return Color(red: 0.90, green: 0.82, blue: 0.44)
        case .income: return Theme.accent
        case .other: return Color(red: 0.92, green: 0.52, blue: 0.68)
        }
    }

    private static let keywords: [(TxCategory, [String])] = [
        (.transport, ["uber", "taxi", "metro", "ride", "rail", "train", "bus", "fuel", "parking", "tram"]),
        (.foodDrink, ["coffee", "cafe", "café", "restaurant", "bistro", "brasserie", "pizza", "sushi", "burger", "bakery", "boulangerie"]),
        (.groceries, ["market", "grocer", "supermarket", "epicerie", "fresh"]),
        (.entertainment, ["streamly", "cinema", "music", "concert", "theatre", "games", "tickets"]),
        (.bills, ["rent", "energy", "electric", "mobile", "internet", "insurance", "water", "gym"]),
        (.shopping, ["shop", "store", "books", "boutique", "fashion", "electronics"]),
    ]

    static func infer(merchant: String, amount: Decimal) -> TxCategory {
        let name = merchant.lowercased()
        if name.contains("magic") { return .other }
        if amount > 0 { return .income }
        for (category, words) in keywords {
            if words.contains(where: { name.contains($0) }) {
                return category
            }
        }
        return .other
    }
}
