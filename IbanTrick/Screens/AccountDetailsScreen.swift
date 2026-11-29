import SwiftUI

/// The reveal screen: large IBAN from `session.displayIban`, plus static bank details.
struct AccountDetailsScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var revealed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                AccountHolderHeader(name: settings.stageName)
                IbanCard(iban: session.displayIban)
                AccountInfoCard()
                BankInfoCard()
            }
            .padding(Theme.spacing)
            .opacity(revealed ? 1 : 0)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Account details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.easeOut(duration: 0.45)) { revealed = true }
        }
    }
}

private struct AccountHolderHeader: View {
    let name: String

    var body: some View {
        HStack(spacing: 14) {
            InitialsAvatar(name: name, size: 46)
            VStack(alignment: .leading, spacing: 2) {
                Text("Account holder")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                Text(name)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
            }
            Spacer()
        }
    }
}

/// Big, grouped, monospaced, high-contrast IBAN in a flat card. Not selectable.
private struct IbanCard: View {
    let iban: String

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("IBAN")
                    .sectionCaption()
                Spacer()
                Pill(text: "Verified", symbol: "checkmark.seal", tint: Theme.textSecondary)
            }
            Text(iban)
                .font(Theme.mono(.title, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(3)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
            Divider()
                .overlay(Theme.separator)
            HStack(alignment: .top) {
                MiniField(label: "BIC", value: DemoData.bic)
                Spacer()
                MiniField(label: "Currency", value: "EUR")
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .lumenSurface()
    }
}

private struct MiniField: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
            Text(value)
                .font(Theme.mono(.title3))
                .foregroundStyle(Theme.textPrimary)
        }
    }
}

private struct AccountInfoCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Account")
                .sectionCaption()
                .padding(.horizontal, 4)
            VStack(spacing: 0) {
                InfoRow(label: "Account type", value: DemoData.accountType)
                AccountDivider()
                InfoRow(label: "Currency", value: DemoData.currency)
                AccountDivider()
                StatusRow()
                AccountDivider()
                InfoRow(label: "Opened", value: DemoData.openedOn)
            }
            .lumenSurface()
        }
    }
}

private struct BankInfoCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bank")
                .sectionCaption()
                .padding(.horizontal, 4)
            VStack(spacing: 0) {
                InfoRow(label: "Bank", value: DemoData.bankName)
                AccountDivider()
                InfoRow(label: "BIC / SWIFT", value: DemoData.bic, mono: true)
                AccountDivider()
                InfoRow(label: "Address", value: DemoData.bankAddress)
            }
            .lumenSurface()
        }
    }
}

private struct StatusRow: View {
    var body: some View {
        HStack {
            Text("Status")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            HStack(spacing: 6) {
                Circle()
                    .fill(Theme.accent)
                    .frame(width: 6, height: 6)
                Text("Active")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textPrimary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

private struct AccountDivider: View {
    var body: some View {
        Divider()
            .overlay(Theme.separator)
            .padding(.leading, 16)
    }
}
