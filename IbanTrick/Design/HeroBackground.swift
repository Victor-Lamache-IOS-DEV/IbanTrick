import SwiftUI

/// Concentric circles around an anchor point; clipped by the container to read as arcs.
struct ConcentricRings: Shape {
    var count: Int = 6
    var anchor: UnitPoint = .bottomTrailing

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard count > 0 else { return path }
        let center = CGPoint(
            x: rect.minX + rect.width * anchor.x,
            y: rect.minY + rect.height * anchor.y
        )
        let maxRadius: CGFloat = max(rect.width, rect.height) * 1.1
        let step: CGFloat = maxRadius / CGFloat(count)
        for index in 1...count {
            let radius: CGFloat = step * CGFloat(index)
            let box = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            path.addEllipse(in: box)
        }
        return path
    }
}

/// Dark gradient with an accent glow and thin arcs, for the balance card.
struct HeroBackground: View {
    var glow: UnitPoint = .topTrailing
    var rings: UnitPoint = .bottomTrailing

    var body: some View {
        ZStack {
            Theme.heroGradient
            RadialGradient(
                colors: [Theme.accent.opacity(0.40), Color.clear],
                center: glow,
                startRadius: 0,
                endRadius: 280
            )
            ConcentricRings(count: 6, anchor: rings)
                .stroke(Theme.accent.opacity(0.14), lineWidth: 1)
        }
    }
}

/// Full-screen backdrop for the lock screen.
struct LockBackground: View {
    var body: some View {
        ZStack {
            Theme.background
            RadialGradient(
                colors: [Theme.accent.opacity(0.26), Color.clear],
                center: .top,
                startRadius: 0,
                endRadius: 460
            )
            ConcentricRings(count: 9, anchor: UnitPoint(x: 0.5, y: 0.32))
                .stroke(Theme.accent.opacity(0.07), lineWidth: 1)
        }
        .ignoresSafeArea()
    }
}
