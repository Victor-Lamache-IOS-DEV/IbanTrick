import Foundation
import Combine

/// In-memory record of recent volume events for the hidden settings "Input test" panel.
/// Nothing here is persisted or logged.
@MainActor
final class InputDebug: ObservableObject {
    static let shared = InputDebug()

    @Published private(set) var lastEvents: [String] = []
    @Published private(set) var lastOutcome: String = "None yet"
    @Published private(set) var eventCount: Int = 0
    @Published var kvoStatus: String = "Not started"
    @Published var rawVolumeChanges: Int = 0
    @Published var lastRawVolume: String = "none yet"

    private let maxEvents = 8

    private init() {}

    func record(_ event: VolumeEvent, outcome: EntryOutcome) {
        let name: String
        switch event {
        case .up: name = "Up"
        case .down: name = "Down"
        case .holdDown: name = "Hold Down"
        }
        var events: [String] = lastEvents
        events.insert(name, at: 0)
        if events.count > maxEvents {
            events.removeLast(events.count - maxEvents)
        }
        lastEvents = events
        eventCount += 1
        lastOutcome = Self.describe(outcome)
    }

    func resetCounters() {
        lastEvents = []
        eventCount = 0
        rawVolumeChanges = 0
        lastOutcome = "None yet"
    }

    private static func describe(_ outcome: EntryOutcome) -> String {
        switch outcome {
        case .none: return "Counted / ignored"
        case .digitConfirmed(let value): return "Digit confirmed: " + String(value)
        case .completed: return "Complete, IBAN changed"
        case .cleared: return "Cleared"
        }
    }
}
