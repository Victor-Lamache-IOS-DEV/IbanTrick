import Foundation

/// Pure press-duration classifier for the Volume Down button. Time is injected.
struct HoldDetector {
    private let threshold: TimeInterval
    private var startedAt: TimeInterval?

    init(threshold: TimeInterval = 0.8) {
        self.threshold = threshold
    }

    mutating func downBegan(at time: TimeInterval) {
        startedAt = time
    }

    /// `.holdDown` if held at least `threshold`, else `.down`.
    mutating func downEnded(at time: TimeInterval) -> VolumeEvent {
        defer { startedAt = nil }
        guard let start = startedAt else { return .down }
        return time - start >= threshold ? .holdDown : .down
    }

    mutating func reset() {
        startedAt = nil
    }
}
