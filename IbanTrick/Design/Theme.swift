import SwiftUI

/// Calm, flat, dark palette: neutral near-black surfaces and one muted slate-blue accent.
/// Fictional "Lumen Bank" look.
enum Theme {
    /// Muted slate blue. Used sparingly: primary action, selected tab, small highlights.
    static let accent = Color(red: 0.58, green: 0.66, blue: 0.80)
    /// Flat dark slate, used for the card visual.
    static let accentDeep = Color(red: 0.17, green: 0.19, blue: 0.23)
    static let background = Color(red: 0.055, green: 0.055, blue: 0.06)
    static let card = Color(red: 0.095, green: 0.095, blue: 0.10)
    static let cardElevated = Color(red: 0.15, green: 0.15, blue: 0.16)
    static let separator = Color.white.opacity(0.08)
    /// Thin border for flat surfaces.
    static let hairline = Color.white.opacity(0.09)
    static let textPrimary = Color(white: 0.96)
    static let textSecondary = Color.white.opacity(0.58)
    static let textTertiary = Color.white.opacity(0.36)
    static let negative = Color(red: 0.86, green: 0.55, blue: 0.53)
    static let positive = accent

    static let spacing: CGFloat = 20
    static let cardRadius: CGFloat = 16
    static let smallRadius: CGFloat = 12

    /// Monospaced design; reserved for IBAN, BIC and card numbers.
    static func mono(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .monospaced).weight(weight)
    }

    /// Shades of the single accent for charts, strongest first.
    static func chartShade(_ index: Int) -> Color {
        let levels: [Double] = [1.0, 0.72, 0.52, 0.38, 0.28, 0.21, 0.16, 0.12]
        let safe = min(max(index, 0), levels.count - 1)
        return accent.opacity(levels[safe])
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

    /// Kept for compatibility; now a flat fill (no visible gradient).
    static var heroGradient: LinearGradient {
        LinearGradient(
            colors: [card, card],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

extension View {
    /// Flat card surface with a hairline border; no shadow, no material.
    func lumenCard() -> some View {
        self
            .padding(Theme.spacing)
            .lumenSurface()
    }

    /// Same surface as `lumenCard()` without the inner padding.
    func lumenSurface() -> some View {
        self
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .strokeBorder(Theme.hairline, lineWidth: 1)
            )
    }

    /// Small uppercase section caption style.
    func sectionCaption() -> some View {
        self
            .font(.caption.weight(.medium))
            .foregroundStyle(Theme.textSecondary)
            .textCase(.uppercase)
            .tracking(0.8)
    }

    /// Inert features answer with this alert. Nothing in the app moves money.
    func demoAlert(isPresented: Binding<Bool>) -> some View {
        self.alert("Not available in this demo", isPresented: isPresented) {
            Button("OK", role: .cancel) {}
        }
    }
}
