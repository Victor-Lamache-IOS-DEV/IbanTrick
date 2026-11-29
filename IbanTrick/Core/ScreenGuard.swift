import UIKit

/// Pocket-mode screen handling: black screen, no auto-lock. Idempotent.
@MainActor
enum ScreenGuard {
    private static var savedBrightness: CGFloat?

    static func enterPocket() {
        if savedBrightness == nil {
            savedBrightness = UIScreen.main.brightness
        }
        UIScreen.main.brightness = 0
        UIApplication.shared.isIdleTimerDisabled = true
    }

    static func exitPocket() {
        if let saved = savedBrightness {
            UIScreen.main.brightness = saved
            savedBrightness = nil
        }
        UIApplication.shared.isIdleTimerDisabled = false
    }
}
