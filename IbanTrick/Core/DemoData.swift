import Foundation

/// Fixed demo savings pot.
struct SavingsPot: Identifiable {
    let name: String
    let symbol: String
    let saved: Decimal
    let goal: Decimal

    var id: String { name }

    var progress: Double {
        guard goal > 0 else { return 0 }
        return (saved / goal).asDouble
    }
}

/// Static, fictional demo content. No secret data lives here.
enum DemoData {
    static let maskedCard = "•••• 4821"
    static let cardExpiry = "09/29"
    static let bic = "LUMNXX00"
    static let accountType = "Lumen Current Account"
    static let currency = "EUR · Euro"
    static let bankName = "Lumen Bank SA"
    static let bankAddress = "12 Rue des Lumières, 75000 Paris"
    static let openedOn = "14 March 2021"
    static let customerSince = "Customer since March 2021"
    static let plan = "Lumen Plus"
    /// Spending change vs last month, in percent (demo value).
    static let insightsDeltaPercent = -12

    static let pots: [SavingsPot] = [
        SavingsPot(name: "Holidays", symbol: "airplane", saved: dec("1240"), goal: dec("2000")),
        SavingsPot(name: "Emergency fund", symbol: "lifepreserver", saved: dec("3150"), goal: dec("5000")),
        SavingsPot(name: "New laptop", symbol: "laptopcomputer", saved: dec("410"), goal: dec("1400")),
    ]

    static let payees: [String] = [
        "Sam Rivera", "Léa Moreau", "Jonas Berg", "Mia Costa", "Theo Laurent", "Nina Okafor",
    ]

    private static func dec(_ text: String) -> Decimal {
        Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")) ?? 0
    }
}
