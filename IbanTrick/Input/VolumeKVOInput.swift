import AVFoundation
import MediaPlayer
import UIKit

/// Fallback input: infers Up/Down from the direction of `outputVolume` changes.
/// No hold detection. The system volume HUD is hidden with an off-screen MPVolumeView.
/// Inherent limit: presses at maximum or minimum volume change nothing, so they
/// are invisible to this fallback.
final class VolumeKVOInput: VolumeInput {
    var onEvent: ((VolumeEvent) -> Void)?
    /// Experimental: hide the system volume pop-up and re-centre the volume.
    /// Off by default (the proven approach). Set before start().
    var hideHUD = false

    private var sceneObserver: NSObjectProtocol?

    private let session = AVAudioSession.sharedInstance()
    private var observation: NSKeyValueObservation?
    private var routeObserver: NSObjectProtocol?
    private var lastVolume: Float = -1
    private var ignoreChangesUntil: TimeInterval = 0
    private var isRunning = false
    private var hudHider: MPVolumeView?
    private var recentreWork: DispatchWorkItem?
    private var expectedRecentre: (value: Float, deadline: TimeInterval)?

    /// Volume the input re-centres to. Each digit d raises the volume d steps and
    /// lowers it one, so the level drifts; at the limits presses change nothing and
    /// are lost. 0.375 (about 6 of 16 steps) leaves headroom for nine Ups in a row
    /// in both directions. Re-centring runs after 0.5 s of idle and is ignored as an
    /// input event. UNVERIFIED on device (UISlider inside MPVolumeView is a known
    /// but unofficial technique).
    private static let centre: Float = 0.375
    private static let centreTolerance: Float = 0.08

    func start() {
        guard !isRunning else { return }
        isRunning = true

        SilentAudioPlayer.shared.start()
        lastVolume = session.outputVolume
        ignoreChangesUntil = Date.timeIntervalSinceReferenceDate + 0.15
        if hideHUD {
            installHUDHider()
            if hudHider != nil { scheduleRecentre() }
        }
        let startText = String(format: "%.2f", Double(lastVolume))
        let hudText = hideHUD ? "on" : "off"
        Task { @MainActor in
            InputDebug.shared.kvoStatus = "KVO started, volume now " + startText + ", HUD hider: " + hudText
        }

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
        recentreWork?.cancel()
        recentreWork = nil
        expectedRecentre = nil
        observation?.invalidate()
        observation = nil
        if let routeObserver {
            NotificationCenter.default.removeObserver(routeObserver)
        }
        routeObserver = nil
        removeSceneObserver()
        hudHider?.removeFromSuperview()
        hudHider = nil
        // SilentAudioPlayer is owned by InputCoordinator.audio(active:), not stopped here.
    }

    private func handleVolumeChange(_ volume: Float) {
        guard isRunning else { return }
        let rawText = String(format: "%.2f", Double(volume))
        Task { @MainActor in
            InputDebug.shared.rawVolumeChanges += 1
            InputDebug.shared.lastRawVolume = rawText
        }
        let previous = lastVolume
        lastVolume = volume
        guard abs(volume - previous) > 0.001,
              Date.timeIntervalSinceReferenceDate >= ignoreChangesUntil else { return }
        // Our own re-centre lands exactly on the target: swallow only that change,
        // so a real press made right after it is never lost.
        if let target = expectedRecentre,
           Date.timeIntervalSinceReferenceDate < target.deadline,
           abs(volume - target.value) < 0.02 {
            expectedRecentre = nil
            return
        }
        if hideHUD { scheduleRecentre() }
        onEvent?(volume > previous ? .up : .down)
    }

    /// Debounces 0.5 s of idle, then re-centres if the volume drifted.
    private func scheduleRecentre() {
        recentreWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.recentreIfNeeded()
        }
        recentreWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: work)
    }

    private func recentreIfNeeded() {
        guard isRunning,
              abs(session.outputVolume - Self.centre) > Self.centreTolerance,
              let slider = hudHider?.subviews.compactMap({ $0 as? UISlider }).first else { return }
        // Our own change must not be reported as Up/Down (see handleVolumeChange).
        expectedRecentre = (Self.centre, Date.timeIntervalSinceReferenceDate + 1.0)
        slider.value = Self.centre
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
