import SwiftUI

struct RootView: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore

    var body: some View {
        Group {
            if session.isUnlocked {
                HomeScreen()
            } else {
                LockScreen()
            }
        }
        .preferredColorScheme(.dark)
    }
}
