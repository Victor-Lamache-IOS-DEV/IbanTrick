import AVKit
import UIKit

/// Primary input: hardware volume buttons via AVCaptureEventInteraction.
/// Does not change the system volume or show the HUD.
final class CaptureEventInput: VolumeInput {
    var onEvent: ((VolumeEvent) -> Void)?

    let view: UIView = {
        let v = UIView()
        v.backgroundColor = .clear
        return v
    }()

    private var interaction: AVCaptureEventInteraction?
    private var detector = HoldDetector()

    /// UNVERIFIED ASSUMPTION: primary handler = Volume Up, secondary = Volume Down.
    /// If a device test shows the opposite, swap the value here (one line).
    private static let primaryIsVolumeUp = true

    init() {
        let up: (AVCaptureEvent) -> Void = { [weak self] event in self?.handleUp(event) }
        let down: (AVCaptureEvent) -> Void = { [weak self] event in self?.handleDown(event) }
        let i = AVCaptureEventInteraction(
            primaryEventHandler: Self.primaryIsVolumeUp ? up : down,
            secondaryEventHandler: Self.primaryIsVolumeUp ? down : up
        )
        i.isEnabled = false
        view.addInteraction(i)
        interaction = i
    }

    func start() { interaction?.isEnabled = true }

    func stop() {
        interaction?.isEnabled = false
        detector.reset()
    }

    private func handleUp(_ event: AVCaptureEvent) {
        guard event.phase == .began else { return }
        emit(.up)
    }

    private func handleDown(_ event: AVCaptureEvent) {
        let now = ProcessInfo.processInfo.systemUptime
        switch event.phase {
        case .began:
            detector.downBegan(at: now)
        case .ended:
            emit(detector.downEnded(at: now))
        case .cancelled:
            detector.reset()
        @unknown default:
            break
        }
    }

    private func emit(_ e: VolumeEvent) {
        if Thread.isMainThread {
            onEvent?(e)
        } else {
            DispatchQueue.main.async { [weak self] in self?.onEvent?(e) }
        }
    }
}
