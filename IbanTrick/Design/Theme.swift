import SwiftUI

/// Dark-first palette with a single accent colour. Fictional "Lumen Bank" look.
enum Theme {
    static let accent = Color(red: 0.36, green: 0.89, blue: 0.78)
    /// Dark shade of the accent, used for gradients only.
    static let accentDeep = Color(red: 0.04, green: 0.26, blue: 0.24)
    static let background = Color(red: 0.04, green: 0.05, blue: 0.08)
    static let card = Color(red: 0.09, green: 0.10, blue: 0.14)
    static let cardElevated = Color(red: 0.14, green: 0.15, blue: 0.20)
    static let separator = Color.white.opacity(0.08)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.4)
    static let negative = Color(red: 1.0, green: 0.55, blue: 0.55)
    static let positive = accent

    static let spacing: CGFloat = 20
    static let cardRadius: CGFloat = 24
    static let smallRadius: CGFloat = 16

    /// Monospaced digits for IBAN and amounts.
    static func mono(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .monospaced).weight(weight)
    }

    static func money(_ value: Decimal) -> String {
        value.formatted(.currency(code: "EUR"))
    }

    /// Whole-euro amount, e.g. "€1,240".
    static func moneyShort(_ value: Decimal) -> String {
        value.formatted(.currency(code: "EUR").precision(.fractionLength(0)))
    }

    /// "+€12.00" for inflows, "-€4.80" for outflows.
    static func signedMoney(_ value: Decimal) -> String {
        if value > 0 {
            return "+" + money(value)
        }
        return money(value)
    }

    /// Accent-tinted gradient built from dark shades, for hero surfaces.
    static var heroGradient: LinearGradient {
        LinearGradient(
            colors: [accentDeep, card, background],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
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

    /// Same surface as `lumenCard()` without the inner padding.
    func lumenSurface() -> some View {
        self
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }

    /// Small uppercase section caption style.
    func sectionCaption() -> some View {
        self
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.textSecondary)
            .textCase(.uppercase)
    }

    /// Inert features answer with this alert. Nothing in the app moves money.
    func demoAlert(isPresented: Binding<Bool>) -> some View {
        self.alert("Not available in this demo", isPresented: isPresented) {
            Button("OK", role: .cancel) {}
        }
    }
}
