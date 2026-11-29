import SwiftUI

/// Read-only transaction detail. No receipt, share, export or copy actions.
struct TransactionDetailScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    let transaction: Transaction

    /// Latest stored version, in case it was edited in the hidden settings.
    private var current: Transaction {
        let id = transaction.id
        return settings.transactions.first(where: { $0.id == id }) ?? transaction
    }

    private var category: TxCategory {
        TxCategory.infer(merchant: current.merchant, amount: current.amount)
    }

    private var reference: String {
        String(current.id.uuidString.prefix(8)).uppercased()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                TransactionDetailHeader(transaction: current, category: category)
                detailsCard
            }
            .padding(Theme.spacing)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Transaction")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var detailsCard: some View {
        VStack(spacing: 0) {
            InfoRow(label: "Date", value: current.date.formatted(date: .long, time: .omitted))
            divider
            InfoRow(label: "Time", value: current.date.formatted(date: .omitted, time: .shortened))
            divider
            statusRow
            divider
            if current.amount < 0 {
                InfoRow(label: "Paid with", value: "Lumen card " + DemoData.maskedCard)
            } else {
                InfoRow(label: "Received in", value: "Current account")
            }
            divider
            InfoRow(label: "Reference", value: reference, mono: true)
        }
        .lumenSurface()
    }

    private var statusRow: some View {
        HStack {
            Text("Status")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Pill(text: "Completed", symbol: "checkmark.circle.fill")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var divider: some View {
        Divider()
            .overlay(Theme.separator)
            .padding(.leading, 16)
    }
}

private struct TransactionDetailHeader: View {
    let transaction: Transaction
    let category: TxCategory

    var body: some View {
        VStack(spacing: 12) {
            CategoryIcon(category: category, size: 68)
            Text(transaction.merchant)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
            Text(Theme.signedMoney(transaction.amount))
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .monospacedDigit()
                .foregroundStyle(transaction.amount > 0 ? Theme.positive : Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Pill(text: category.title, symbol: category.symbol, tint: category.tint)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }
}
