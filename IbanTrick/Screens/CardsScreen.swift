import SwiftUI

struct CardsScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var frozen = false
    @State private var showDemoAlert = false

    private let items: [MenuItem] = [
        MenuItem(title: "Show card details", symbol: "eye"),
        MenuItem(title: "Card PIN", symbol: "lock"),
        MenuItem(title: "Card limits", symbol: "slider.horizontal.3", subtitle: "€2,500 per month"),
        MenuItem(title: "Online payments", symbol: "globe", subtitle: "Enabled"),
        MenuItem(title: "ATM withdrawals", symbol: "banknote", subtitle: "Enabled"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    LumenCardView(holder: settings.stageName, frozen: frozen)
                    CardSummaryRow()
                    freezeToggle
                    MenuGroup(items: items) { _ in
                        showDemoAlert = true
                    }
                }
                .padding(Theme.spacing)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Cards")
            .demoAlert(isPresented: $showDemoAlert)
        }
    }

    private var freezeToggle: some View {
        Toggle(isOn: $frozen.animation(.easeInOut(duration: 0.3))) {
            HStack(spacing: 14) {
                Image(systemName: "snowflake")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 34, height: 34)
                    .background(Theme.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Freeze card")
                        .font(.body)
                        .foregroundStyle(Theme.textPrimary)
                    Text(frozen ? "Card is frozen" : "Temporarily block your card")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .tint(Theme.accent)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .lumenSurface()
    }
}

private struct CardSummaryRow: View {
    var body: some View {
        HStack(spacing: 12) {
            CardStat(label: "Card", value: "Virtual debit")
            CardStat(label: "Expires", value: DemoData.cardExpiry)
            CardStat(label: "Number", value: "•••• 4821")
        }
    }
}

private struct CardStat: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .lumenSurface()
    }
}
