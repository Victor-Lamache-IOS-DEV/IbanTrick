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
}
