import SwiftUI
import UIKit

protocol VolumeInput: AnyObject {
    var onEvent: ((VolumeEvent) -> Void)? { get set }
    func start()
    func stop()
}

/// Invisible host for the input. Only `CaptureEventInput` needs a view
/// (it owns the UIView carrying the interaction); other inputs get an empty one.
struct VolumeInputView: UIViewRepresentable {
    let input: VolumeInput

    init(input: VolumeInput) {
        self.input = input
    }

    func makeUIView(context: Context) -> UIView {
        if let capture = input as? CaptureEventInput {
            return capture.view
        }
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}
