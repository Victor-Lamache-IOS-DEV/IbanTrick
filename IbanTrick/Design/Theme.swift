import SwiftUI

/// Dark-first palette with a single accent colour. Fictional "Lumen Bank" look.
enum Theme {
    static let accent = Color(red: 0.36, green: 0.89, blue: 0.78)
    static let background = Color(red: 0.04, green: 0.05, blue: 0.08)
    static let card = Color(red: 0.09, green: 0.10, blue: 0.14)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let negative = Color(red: 1.0, green: 0.55, blue: 0.55)

    static let spacing: CGFloat = 20
    static let cardRadius: CGFloat = 24

    /// Monospaced digits for IBAN and amounts.
    static func mono(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .monospaced).weight(weight)
    }

    static func money(_ value: Decimal) -> String {
        value.formatted(.currency(code: "EUR"))
    }
}

extension View {
    /// Rounded card surface using a native material; no shadow.
    func lumenCard() -> some View {
        self
            .padding(Theme.spacing)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}
