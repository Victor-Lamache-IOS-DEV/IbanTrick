import SwiftUI

/// Blank black screen. Only a double-tap does anything: back to the lock screen.
struct PocketModeView: View {
    @EnvironmentObject var session: Session

    var body: some View {
        Color.black
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                session.isPocketMode = false
                session.isUnlocked = false
            }
            .statusBarHidden(true)
            .persistentSystemOverlays(.hidden)
    }
}
