import UIKit

enum Haptics {
    static func digit() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func complete() {
        let g = UINotificationFeedbackGenerator()
        g.notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            g.notificationOccurred(.success)
        }
    }

    /// Two warning vibrations: the system volume is too high or too low.
    static func volumeWarning() {
        let g = UINotificationFeedbackGenerator()
        g.notificationOccurred(.warning)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            g.notificationOccurred(.warning)
        }
    }
}
