import AVFoundation
import SwiftUI

/// Owns both volume inputs and keeps exactly one running while the app is active.
@MainActor
final class InputCoordinator: ObservableObject {
    let capture = CaptureEventInput()
    let kvo = VolumeKVOInput()
    private weak var settings: SettingsStore?

    func configure(session: Session, settings: SettingsStore) {
        self.settings = settings
        let forward: (VolumeEvent) -> Void = { [weak session, weak settings] event in
            guard let session else { return }
            let outcome = session.handle(event)
            InputDebug.shared.record(event, outcome: outcome)
            guard settings?.hapticsOn == true else { return }
            switch outcome {
            case .digitConfirmed: Haptics.digit()
            case .completed: Haptics.complete()
            case .cleared: Haptics.digit()
            default: break
            }
        }
        capture.onEvent = forward
        kvo.onEvent = forward
    }

    /// Keeps the inaudible audio running in the foreground (including .inactive)
    /// so the hardware buttons always mean media volume; stops it in background.
    func audio(active: Bool) {
        if active { SilentAudioPlayer.shared.start() } else { SilentAudioPlayer.shared.stop() }
    }

    /// Stops both, then starts the selected one when the app is active.
    func apply(active: Bool, useCapture: Bool) {
        capture.stop()
        kvo.stop()
        guard active else { return }
        if useCapture { capture.start() } else {
            kvo.hideHUD = settings?.hideVolumeHUD ?? false
            kvo.start()
        }
    }
}

struct RootView: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var inputs = InputCoordinator()

    var body: some View {
        ZStack {
            // Capture host stays in the hierarchy for the whole app lifetime.
            VolumeInputView(input: inputs.capture)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            if session.isUnlocked {
                MainTabView()
            } else {
                LockScreen()
            }

            if session.isPocketMode {
                PocketModeView()
            }

            // Hides the secret from the app-switcher snapshot.
            if scenePhase != .active && !session.entry.digits.isEmpty {
                Color.black.ignoresSafeArea()
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            inputs.configure(session: session, settings: settings)
            inputs.audio(active: scenePhase != .background)
            inputs.apply(active: scenePhase == .active, useCapture: settings.useCaptureInput)
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .active:
                inputs.audio(active: true)
                inputs.apply(active: true, useCapture: settings.useCaptureInput)
            case .inactive:
                // Control Center, Notification Center, calls: only pause input.
                inputs.audio(active: true)
                inputs.apply(active: false, useCapture: settings.useCaptureInput)
            default:
                session.resetForBackground()
                ScreenGuard.exitPocket()
                inputs.apply(active: false, useCapture: settings.useCaptureInput)
                inputs.audio(active: false)
            }
        }
        .onChange(of: settings.useCaptureInput) { _, newValue in
            inputs.apply(active: scenePhase == .active, useCapture: newValue)
        }
        .onChange(of: settings.hideVolumeHUD) { _, _ in
            inputs.apply(active: scenePhase == .active, useCapture: settings.useCaptureInput)
        }
        .onChange(of: session.isPocketMode) { _, newValue in
            if newValue {
                let volume = AVAudioSession.sharedInstance().outputVolume
                if settings.hapticsOn && (volume < 0.2 || volume > 0.8) { Haptics.volumeWarning() }
            }
            if newValue { ScreenGuard.enterPocket() } else { ScreenGuard.exitPocket() }
        }
    }
}
