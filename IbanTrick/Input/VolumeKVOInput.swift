import AVFoundation
import MediaPlayer
import UIKit

/// Fallback input: infers Up/Down from the direction of `outputVolume` changes.
/// No hold detection. The system volume HUD is hidden with an off-screen MPVolumeView.
/// Inherent limit: presses at maximum or minimum volume change nothing, so they
/// are invisible to this fallback.
final class VolumeKVOInput: VolumeInput {
    var onEvent: ((VolumeEvent) -> Void)?

    private var sceneObserver: NSObjectProtocol?

    private let session = AVAudioSession.sharedInstance()
    private var observation: NSKeyValueObservation?
    private var routeObserver: NSObjectProtocol?
    private var lastVolume: Float = -1
    private var ignoreChangesUntil: TimeInterval = 0
    private var isRunning = false
    private var hudHider: MPVolumeView?

    func start() {
        guard !isRunning else { return }
        isRunning = true

        SilentAudioPlayer.shared.start()
        lastVolume = session.outputVolume
        ignoreChangesUntil = Date.timeIntervalSinceReferenceDate + 0.4
        installHUDHider()

        observation = session.observe(\.outputVolume, options: [.new]) { [weak self] session, _ in
            let volume = session.outputVolume
            DispatchQueue.main.async { self?.handleVolumeChange(volume) }
        }

        routeObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: session,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            self.lastVolume = self.session.outputVolume
            self.ignoreChangesUntil = Date.timeIntervalSinceReferenceDate + 0.5
        }
    }

    func stop() {
        guard isRunning else { return }
        isRunning = false
        observation?.invalidate()
        observation = nil
        if let routeObserver {
            NotificationCenter.default.removeObserver(routeObserver)
        }
        routeObserver = nil
        removeSceneObserver()
        hudHider?.removeFromSuperview()
        hudHider = nil
        SilentAudioPlayer.shared.stop()
    }

    private func handleVolumeChange(_ volume: Float) {
        guard isRunning else { return }
        let previous = lastVolume
        lastVolume = volume
        guard abs(volume - previous) > 0.001,
              Date.timeIntervalSinceReferenceDate >= ignoreChangesUntil else { return }
        onEvent?(volume > previous ? .up : .down)
    }

    private func installHUDHider() {
        guard hudHider == nil else { return }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }
            ?? scenes.first { $0.activationState == .foregroundActive }?.windows.first
        guard let window else {
            // No window yet: retry once when a scene activates.
            if sceneObserver == nil {
                sceneObserver = NotificationCenter.default.addObserver(
                    forName: UIScene.didActivateNotification,
                    object: nil,
                    queue: .main
                ) { [weak self] _ in
                    guard let self, self.isRunning else { return }
                    self.removeSceneObserver()
                    self.installHUDHider()
                }
            }
            return
        }
        removeSceneObserver()
        let v = MPVolumeView(frame: CGRect(x: -2000, y: -2000, width: 1, height: 1))
        v.alpha = 0.01
        window.addSubview(v)
        hudHider = v
    }

    private func removeSceneObserver() {
        if let sceneObserver {
            NotificationCenter.default.removeObserver(sceneObserver)
        }
        sceneObserver = nil
    }
}
