import AVFoundation
import Foundation

/// Keeps the audio session active (silent engine) so the hardware volume
/// buttons adjust media volume. Produces no audible sound.
/// Main-thread only: start()/stop() must be called on main, and notification
/// handlers hop to main before touching engine state.
final class SilentAudioPlayer {
    static let shared = SilentAudioPlayer()

    private var engine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var wantsRunning = false

    private init() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(handleInterruption(_:)),
                           name: AVAudioSession.interruptionNotification, object: nil)
        center.addObserver(self, selector: #selector(handleMediaServicesReset(_:)),
                           name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        center.addObserver(self, selector: #selector(handleRouteChange(_:)),
                           name: AVAudioSession.routeChangeNotification, object: nil)
    }

    func start() {
        wantsRunning = true
        configureAndStart()
    }

    func stop() {
        wantsRunning = false
        stopEngine()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func configureAndStart() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            Self.report(key: "audio session active", text: "audio session active: yes")
        } catch {
            Self.report(key: "audio session active",
                        text: "audio session active: no (" + error.localizedDescription + ")")
            return
        }

        if engine?.isRunning == true { return }
        stopEngine()

        let newEngine = AVAudioEngine()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2) else {
            Self.report(key: "engine", text: "engine: failed (no audio format)")
            return
        }
        let source = AVAudioSourceNode(format: format) { _, _, _, audioBufferList -> OSStatus in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for buffer in buffers {
                guard let data = buffer.mData else { continue }
                let byteCount = Int(buffer.mDataByteSize)
                data.withMemoryRebound(to: UInt8.self, capacity: byteCount) {
                    $0.initialize(repeating: 0, count: byteCount)
                }
            }
            return noErr
        }

        newEngine.attach(source)
        newEngine.connect(source, to: newEngine.mainMixerNode, format: format)
        newEngine.mainMixerNode.outputVolume = 0
        newEngine.prepare()

        do {
            try newEngine.start()
            self.engine = newEngine
            self.sourceNode = source
            Self.report(key: "engine", text: "engine: running")
        } catch {
            newEngine.stop()
            Self.report(key: "engine", text: "engine: failed (" + error.localizedDescription + ")")
        }
    }

    /// Replaces the status line starting with `key` in the in-memory Input test
    /// status (never persisted).
    private static func report(key: String, text: String) {
        Task { @MainActor in
            let debug = InputDebug.shared
            var lines: [String] = []
            for line in debug.kvoStatus.components(separatedBy: "\n") {
                if line.hasPrefix(key) || line == "Not started" || line.isEmpty { continue }
                lines.append(line)
            }
            lines.append(text)
            debug.kvoStatus = lines.joined(separator: "\n")
        }
    }

    private func stopEngine() {
        engine?.stop()
        if let engine, let sourceNode {
            engine.detach(sourceNode)
        }
        engine = nil
        sourceNode = nil
    }

    private func restartIfNeeded() {
        guard wantsRunning else { return }
        stopEngine()
        configureAndStart()
    }

    @objc private func handleInterruption(_ notification: Notification) {
        guard let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else { return }
        let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
        DispatchQueue.main.async { [weak self] in
            switch type {
            case .began:
                self?.stopEngine()
            case .ended:
                if AVAudioSession.InterruptionOptions(rawValue: rawOptions).contains(.shouldResume) {
                    self?.restartIfNeeded()
                }
            @unknown default:
                break
            }
        }
    }

    @objc private func handleMediaServicesReset(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in self?.restartIfNeeded() }
    }

    @objc private func handleRouteChange(_ notification: Notification) {
        guard let rawReason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
              AVAudioSession.RouteChangeReason(rawValue: rawReason) == .oldDeviceUnavailable else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self, self.wantsRunning else { return }
            self.restartIfNeeded()
        }
    }
}
