import SwiftUI

struct TransactionsScreen: View {
    @EnvironmentObject var settings: SettingsStore

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(settings.transactions.sorted { $0.date > $1.date }) {
                    TransactionRow(transaction: $0)
                }
            }
            .lumenCard()
            .padding(Theme.spacing)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Transactions")
        .navigationBarTitleDisplayMode(.inline)
    }
}
