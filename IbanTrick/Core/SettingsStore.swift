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
        let day: TimeInterval = 86_400
        let now = Date()
        return [
            Transaction(id: UUID(), merchant: "Magic Shop", date: now.addingTimeInterval(-1 * day), amount: amount("-49.90")),
            Transaction(id: UUID(), merchant: "Cafe Lumiere", date: now.addingTimeInterval(-2 * day), amount: amount("-4.80")),
            Transaction(id: UUID(), merchant: "Salary", date: now.addingTimeInterval(-5 * day), amount: amount("2100.00")),
            Transaction(id: UUID(), merchant: "Metro Pass", date: now.addingTimeInterval(-7 * day), amount: amount("-86.40")),
        ]
    }
}
