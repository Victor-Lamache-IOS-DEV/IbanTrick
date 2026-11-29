import Foundation
import Combine

/// UserDefaults-backed prop settings. Never holds or persists the secret digits.
final class SettingsStore: ObservableObject {
    private enum Key {
        static let stageName = "stageName"
        static let baseIban = "baseIban"
        static let digitCount = "digitCount"
        static let balance = "balance"
        static let transactions = "transactions"
        static let hapticsOn = "hapticsOn"
        static let useCaptureInput = "useCaptureInput"
        static let hideVolumeHUD = "hideVolumeHUD"
    }

    private let defaults: UserDefaults

    @Published var stageName: String {
        didSet { defaults.set(stageName, forKey: Key.stageName) }
    }

    /// Always a normalised IBAN; invalid input restores `IbanBuilder.defaultBase`.
    @Published var baseIban: String {
        didSet {
            let normalised = IbanBuilder.normalize(baseIban) ?? IbanBuilder.defaultBase
            if normalised != baseIban { baseIban = normalised }
            defaults.set(normalised, forKey: Key.baseIban)
        }
    }

    /// Clamped to 2...6.
    @Published var digitCount: Int {
        didSet {
            let clamped = min(max(digitCount, 2), 6)
            if clamped != digitCount { digitCount = clamped }
            defaults.set(clamped, forKey: Key.digitCount)
        }
    }

    @Published var balance: Decimal {
        didSet { defaults.set(balance.description, forKey: Key.balance) }
    }

    @Published var transactions: [Transaction] {
        didSet { saveTransactions() }
    }

    @Published var hapticsOn: Bool {
        didSet { defaults.set(hapticsOn, forKey: Key.hapticsOn) }
    }

    @Published var useCaptureInput: Bool {
        didSet { defaults.set(useCaptureInput, forKey: Key.useCaptureInput) }
    }

    @Published var hideVolumeHUD: Bool {
        didSet { defaults.set(hideVolumeHUD, forKey: Key.hideVolumeHUD) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let posix = Locale(identifier: "en_US_POSIX")

        stageName = defaults.string(forKey: Key.stageName) ?? "Alex Martin"

        let storedBase = defaults.string(forKey: Key.baseIban) ?? ""
        baseIban = IbanBuilder.normalize(storedBase) ?? IbanBuilder.defaultBase

        let storedCount = defaults.object(forKey: Key.digitCount) as? Int ?? 4
        digitCount = min(max(storedCount, 2), 6)

        if let text = defaults.string(forKey: Key.balance),
           let value = Decimal(string: text, locale: posix) {
            balance = value
        } else {
            balance = Decimal(string: "2480.50", locale: posix) ?? 2480
        }

        let hadTransactions = defaults.data(forKey: Key.transactions) != nil
        if let data = defaults.data(forKey: Key.transactions),
           let saved = try? JSONDecoder().decode([Transaction].self, from: data) {
            transactions = saved
        } else {
            transactions = Self.defaultTransactions()
        }

        hapticsOn = defaults.object(forKey: Key.hapticsOn) as? Bool ?? true
        useCaptureInput = defaults.object(forKey: Key.useCaptureInput) as? Bool ?? false
        hideVolumeHUD = defaults.object(forKey: Key.hideVolumeHUD) as? Bool ?? false

        // Persist the seeded list once so its dates stay stable across launches.
        if !hadTransactions { saveTransactions() }
    }

    private func saveTransactions() {
        if let data = try? JSONEncoder().encode(transactions) {
            defaults.set(data, forKey: Key.transactions)
        }
    }

    private static func defaultTransactions() -> [Transaction] {
        let posix = Locale(identifier: "en_US_POSIX")
        func amount(_ s: String) -> Decimal { Decimal(string: s, locale: posix) ?? 0 }
        let now = Date()
        /// `days` days and `hours` hours before now.
        func ago(_ days: Double, _ hours: Double) -> Date {
            now.addingTimeInterval(-(days * 86_400 + hours * 3_600))
        }
        func tx(_ merchant: String, _ date: Date, _ value: String) -> Transaction {
            Transaction(id: UUID(), merchant: merchant, date: date, amount: amount(value))
        }
        return [
            tx("Cafe Lumiere", ago(0, 2), "-4.80"),
            tx("Magic Shop", ago(1, 3), "-49.90"),
            tx("FreshMarket", ago(1, 6), "-62.35"),
            tx("CityRide Taxi", ago(2, 4), "-18.60"),
            tx("Streamly", ago(3, 1), "-12.99"),
            tx("Le Petit Bistro", ago(4, 2), "-38.50"),
            tx("Salary · Orion Studio", ago(5, 5), "2100.00"),
            tx("Page & Co Books", ago(6, 3), "-24.00"),
            tx("Cinema Lux", ago(8, 1), "-21.00"),
            tx("Metro Pass", ago(9, 7), "-86.40"),
            tx("Green Grocer", ago(10, 2), "-17.45"),
            tx("Coffee Corner", ago(11, 4), "-3.60"),
            tx("Bright Energy", ago(13, 6), "-54.20"),
            tx("Nova Mobile", ago(15, 3), "-19.99"),
            tx("Transfer from Sam Rivera", ago(17, 5), "45.00"),
            tx("FreshMarket", ago(19, 2), "-48.10"),
            tx("Rent · Lepic Lettings", ago(27, 8), "-950.00"),
        ]
    }
}
