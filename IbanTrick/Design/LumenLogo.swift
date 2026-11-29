import SwiftUI

/// Original classic mark: a rounded square with a geometric "L" and a small point of light.
struct LumenLogo: View {
    var size: CGFloat = 64

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(Theme.textPrimary)
                .frame(width: size, height: size)
            Rectangle()
                .fill(Theme.background)
                .frame(width: size * 0.10, height: size * 0.48)
                .offset(x: size * 0.31, y: size * 0.24)
            Rectangle()
                .fill(Theme.background)
                .frame(width: size * 0.36, height: size * 0.10)
                .offset(x: size * 0.31, y: size * 0.62)
            Circle()
                .fill(Theme.background)
                .frame(width: size * 0.10, height: size * 0.10)
                .offset(x: size * 0.57, y: size * 0.24)
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Lumen Bank")
    }
}
