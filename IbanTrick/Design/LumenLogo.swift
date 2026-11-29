import SwiftUI

/// Original geometric monogram: a disc with an offset circular cutout (crescent).
struct LumenLogo: View {
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            Circle().fill(Theme.accent)
            Circle()
                .fill(Theme.background)
                .frame(width: size * 0.78, height: size * 0.78)
                .offset(x: size * 0.2, y: -size * 0.12)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityLabel("Lumen Bank")
    }
}
