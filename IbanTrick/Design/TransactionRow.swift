import SwiftUI

/// Category icon, merchant, category subtitle and signed amount.
struct TransactionRow: View {
    let transaction: Transaction

    private var category: TxCategory {
        TxCategory.infer(merchant: transaction.merchant, amount: transaction.amount)
    }

    private var subtitle: String {
        let time = transaction.date.formatted(date: .omitted, time: .shortened)
        return category.title + " · " + time
    }

    private var amountColor: Color {
        transaction.amount > 0 ? Theme.positive : Theme.textPrimary
    }

    var body: some View {
        HStack(spacing: 14) {
            CategoryIcon(category: category, size: 42)
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.merchant)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(Theme.signedMoney(transaction.amount))
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(amountColor)
        }
    }
}

/// One day of transactions in a card; rows open the detail screen.
struct DaySectionView: View {
    let section: DaySection
    var showTotal: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(section.title)
                    .sectionCaption()
                Spacer()
                if showTotal {
                    Text(Theme.signedMoney(section.total))
                        .font(.footnote.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(section.items) { tx in
                    DaySectionRow(transaction: tx)
                    if tx.id != section.items.last?.id {
                        Divider()
                            .overlay(Theme.separator)
                            .padding(.leading, 72)
                    }
                }
            }
            .lumenSurface()
        }
    }
}

private struct DaySectionRow: View {
    let transaction: Transaction

    var body: some View {
        NavigationLink {
            TransactionDetailScreen(transaction: transaction)
        } label: {
            TransactionRow(transaction: transaction)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
