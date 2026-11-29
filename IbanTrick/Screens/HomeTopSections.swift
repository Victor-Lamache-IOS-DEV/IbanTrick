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
            InitialsAvatar(name: settings.stageName, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.headline.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("Lumen Bank")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 8)
            LumenLogo(size: 30)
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
            .font(.body)
            .foregroundStyle(Theme.textPrimary)
            .frame(width: 40, height: 40)
            .overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 1))
            .overlay(alignment: .topTrailing) {
                Circle()
                    .fill(Theme.accent)
                    .frame(width: 7, height: 7)
                    .offset(x: -9, y: 9)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Notifications, 2 new")
    }
}

/// Calm statement header: caption and large balance on the page background.
/// Shows a fixed masked account line, never the IBAN.
struct HomeBalanceCard: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore

    private var weekIn: Decimal {
        TxGrouping.inflow(settings.transactions, lastDays: 7)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Current account · EUR")
                .sectionCaption()
            Text(Theme.money(settings.balance))
                .font(.system(size: 46, weight: .light))
                .monospacedDigit()
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            HStack(spacing: 10) {
                Text("Main · " + DemoData.maskedCard)
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                if weekIn > 0 {
                    Text("+" + Theme.money(weekIn) + " this week")
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.top, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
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
                QuickActionLabel(title: "Details", symbol: "building.columns", highlighted: true)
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
    var highlighted: Bool = false

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(highlighted ? Theme.accent : Theme.textPrimary)
                .frame(width: 52, height: 52)
                .overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 1))
                .accessibilityHidden(true)
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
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
                HStack(spacing: 12) {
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
            VStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.title3)
                    .foregroundStyle(Theme.textSecondary)
                Text("New card")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textPrimary)
                Text("Virtual or physical")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(width: 150, height: 183)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .strokeBorder(Theme.hairline, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
