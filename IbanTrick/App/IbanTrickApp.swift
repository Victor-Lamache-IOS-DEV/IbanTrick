import SwiftUI

/// Builds the settings store and session once so they share one instance.
@MainActor
final class AppModel: ObservableObject {
    let settings: SettingsStore
    let session: Session

    init() {
        let store = SettingsStore()
        settings = store
        session = Session(settings: store)
    }
}

@main
struct IbanTrickApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model.session)
                .environmentObject(model.settings)
        }
    }
}
