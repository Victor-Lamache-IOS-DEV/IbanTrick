enum VolumeEvent {
    case up, down, holdDown
}

enum EntryOutcome: Equatable {
    case none, digitConfirmed(Int), completed, cleared
}

/// Builds a secret PIN from volume-button presses.
/// Each `up` adds one to a pending count; `down` confirms the count as a digit
/// (0...9, otherwise the count is discarded); `holdDown` clears everything.
struct SecretEntry {
    private let length: Int
    private var pendingUps = 0
    private(set) var digits: [Int] = []

    init(length: Int) {
        self.length = min(max(length, 2), 6)
    }

    var isComplete: Bool {
        digits.count == length
    }

    mutating func handle(_ e: VolumeEvent) -> EntryOutcome {
        switch e {
        case .holdDown:
            reset()
            return .cleared
        case _ where isComplete:
            return .none
        case .up:
            pendingUps += 1
            return .none
        case .down:
            let value = pendingUps
            pendingUps = 0
            guard (0...9).contains(value) else { return .none }
            digits.append(value)
            return isComplete ? .completed : .digitConfirmed(value)
        }
    }

    mutating func reset() {
        digits = []
        pendingUps = 0
    }
}
