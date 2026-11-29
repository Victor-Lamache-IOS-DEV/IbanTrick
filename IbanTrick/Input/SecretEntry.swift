enum VolumeEvent {
    case up, down, holdDown
}

enum EntryOutcome: Equatable {
    case none, digitConfirmed(Int), completed, cleared
}

/// Builds a secret PIN from volume-button presses.
/// Each `up` adds one to a pending count; `down` confirms the count as a digit
/// (0...9); ten or more Ups then `down` clears everything, as does `holdDown`.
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
            pendingUps = min(pendingUps + 1, 10)
            return .none
        case .down:
            let value = pendingUps
            if value >= 10 {
                // Blind clear: ten or more Ups then Down wipes everything.
                reset()
                return .cleared
            }
            pendingUps = 0
            digits.append(value)
            return isComplete ? .completed : .digitConfirmed(value)
        }
    }

    mutating func reset() {
        digits = []
        pendingUps = 0
    }
}
