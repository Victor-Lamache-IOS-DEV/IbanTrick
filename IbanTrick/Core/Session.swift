import Foundation
import Combine

/// Runtime state. The secret lives only in `entry`, in memory.
@MainActor
final class Session: ObservableObject {
    @Published var isUnlocked = false
    @Published var isPocketMode = false
    @Published private(set) var entry: SecretEntry

    private let settings: SettingsStore
    private var cancellables = Set<AnyCancellable>()

    init(settings: SettingsStore) {
        self.settings = settings
        self.entry = SecretEntry(length: settings.digitCount)
        settings.$digitCount
            .dropFirst()
            .sink { [weak self] count in
                MainActor.assumeIsolated {
                    self?.entry = SecretEntry(length: count)
                }
            }
            .store(in: &cancellables)
    }

    /// Grouped IBAN; the secret is applied only when the entry is complete.
    var displayIban: String {
        let base = IbanBuilder.normalize(settings.baseIban) ?? IbanBuilder.defaultBase
        return IbanBuilder.grouped(
            IbanBuilder.make(base: base, secret: entry.digits, count: settings.digitCount)
        )
    }

    func handle(_ e: VolumeEvent) -> EntryOutcome {
        entry.handle(e)
    }

    func resetForBackground() {
        entry.reset()
        isUnlocked = false
        isPocketMode = false
    }
}
