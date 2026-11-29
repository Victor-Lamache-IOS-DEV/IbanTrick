import SwiftUI

/// Avatar, greeting, logo (3 s long-press opens the hidden settings) and bell.
struct HomeHeader: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @Binding var showSettings: Bool

    private var firstName: String {
        let parts = settings.stageName.split(separator: " ")
        if let first = parts.first {
            return String(first)
        }
        return settings.stageName
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let part: String
        if hour >= 5 && hour < 12 {
            part = "Good morning"
        } else if hour >= 12 && hour < 18 {
            part = "Good afternoon"
        } else {
            part = "Good evening"
        }
        return part + ", " + firstName
    }

    var body: some View {
        HStack(spacing: 12) {
            InitialsAvatar(name: settings.stageName, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("Lumen Bank")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 8)
            LumenLogo(size: 34)
                .onLongPressGesture(minimumDuration: 3) {
                    showSettings = true
                }
            NotificationBell()
        }
    }
}

private struct NotificationBell: View {
    var body: some View {
        Image(systemName: "bell")
            .font(.body.weight(.semibold))
            .foregroundStyle(Theme.textPrimary)
            .frame(width: 42, height: 42)
            .background(Theme.card, in: Circle())
            .overlay(alignment: .topTrailing) {
                Circle()
                    .fill(Theme.accent)
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(Theme.background, lineWidth: 2))
                    .offset(x: -6, y: 6)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Notifications, 2 new")
    }
}

/// Hero balance card. Shows a fixed masked account line, never the IBAN.
struct HomeBalanceCard: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore

    private var weekIn: Decimal {
        TxGrouping.inflow(settings.transactions, lastDays: 7)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Current account")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Text("EUR")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.10), in: Capsule())
            }
            Text(Theme.money(settings.balance))
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .monospacedDigit()
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            HStack {
                Text("Main · " + DemoData.maskedCard)
                    .font(Theme.mono(.subheadline))
                    .foregroundStyle(Theme.textSecondary)
                Spacer(minLength: 8)
                if weekIn > 0 {
                    Pill(text: "+" + Theme.money(weekIn) + " this week", symbol: "arrow.up.right")
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            HeroBackground()
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Theme.accent.opacity(0.22), lineWidth: 1)
        )
    }
}

/// Add money / Transfer / Request are inert; only Details navigates.
struct HomeQuickActions: View {
    @Binding var showDemoAlert: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            QuickActionButton(title: "Add money", symbol: "plus") {
                showDemoAlert = true
            }
            QuickActionButton(title: "Transfer", symbol: "arrow.left.arrow.right") {
                showDemoAlert = true
            }
            QuickActionButton(title: "Request", symbol: "arrow.down.left") {
                showDemoAlert = true
            }
            NavigationLink {
                AccountDetailsScreen()
            } label: {
                QuickActionLabel(title: "Details", symbol: "building.columns")
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct QuickActionButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            QuickActionLabel(title: title, symbol: symbol)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }
}

private struct QuickActionLabel: View {
    let title: String
    let symbol: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 56, height: 56)
                .background(Theme.cardElevated, in: Circle())
                .accessibilityHidden(true)
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .contentShape(Rectangle())
    }
}

/// Horizontally scrolling card strip.
struct HomeCardsStrip: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @Binding var showDemoAlert: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Cards")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    LumenCardView(holder: settings.stageName)
                        .frame(width: 290, height: 183)
                    AddCardTile {
                        showDemoAlert = true
                    }
                }
                .padding(.horizontal, Theme.spacing)
            }
            .padding(.horizontal, -Theme.spacing)
        }
    }
}

private struct AddCardTile: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                Text("New card")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text("Virtual or physical")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(width: 150, height: 183)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Theme.textTertiary, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            )
        }
        .buttonStyle(.plain)
    }
}
