import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var showSettings = false

    private var recent: [Transaction] {
        Array(settings.transactions.sorted { $0.date > $1.date }.prefix(4))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacing) {
                    HStack {
                        LumenLogo(size: 40)
                            .onLongPressGesture(minimumDuration: 3) {
                                showSettings = true
                            }
                        Text("Lumen Bank")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Current account")
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                        Text(Theme.money(settings.balance))
                            .font(Theme.mono(.largeTitle, weight: .semibold))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                            .foregroundStyle(Theme.textPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lumenCard()

                    HStack(spacing: 12) {
                        NavigationLink {
                            AccountDetailsScreen()
                        } label: {
                            Label("Account details", systemImage: "creditcard")
                                .frame(maxWidth: .infinity)
                        }
                        NavigationLink {
                            TransactionsScreen()
                        } label: {
                            Label("Transactions", systemImage: "list.bullet")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(Theme.accent)

                    Text("Recent")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    VStack(spacing: 16) {
                        ForEach(recent) { TransactionRow(transaction: $0) }
                    }
                    .lumenCard()
                }
                .padding(Theme.spacing)
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showSettings) {
            SettingsScreen()
        }
    }
}

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.merchant)
                    .font(.body)
                    .foregroundStyle(Theme.textPrimary)
                Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Text(Theme.money(transaction.amount))
                .font(Theme.mono(.body))
                .foregroundStyle(transaction.amount < 0 ? Theme.negative : Theme.textPrimary)
        }
    }
}
