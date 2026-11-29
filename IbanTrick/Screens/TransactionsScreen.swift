import SwiftUI

enum TxFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case moneyIn = "Money in"
    case moneyOut = "Money out"

    var id: String { rawValue }

    func matches(_ tx: Transaction) -> Bool {
        switch self {
        case .all: return true
        case .moneyIn: return tx.amount > 0
        case .moneyOut: return tx.amount < 0
        }
    }
}

struct TransactionsScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var query = ""
    @State private var filter: TxFilter = .all

    private var sections: [DaySection] {
        let text = query.trimmingCharacters(in: .whitespaces)
        let matching: [Transaction] = settings.transactions.filter { tx in
            guard filter.matches(tx) else { return false }
            if text.isEmpty { return true }
            let category = TxCategory.infer(merchant: tx.merchant, amount: tx.amount)
            return tx.merchant.localizedCaseInsensitiveContains(text)
                || category.title.localizedCaseInsensitiveContains(text)
        }
        return TxGrouping.byDay(matching)
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 22) {
                filterBar
                if sections.isEmpty {
                    emptyState
                } else {
                    ForEach(sections) { section in
                        DaySectionView(section: section, showTotal: true)
                    }
                }
            }
            .padding(.horizontal, Theme.spacing)
            .padding(.vertical, 12)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Transactions")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $query, prompt: "Search transactions")
    }

    private var filterBar: some View {
        HStack(spacing: 8) {
            ForEach(TxFilter.allCases) { option in
                FilterChip(title: option.rawValue, isSelected: option == filter) {
                    withAnimation(.easeOut(duration: 0.2)) { filter = option }
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.largeTitle)
                .foregroundStyle(Theme.textTertiary)
            Text("No transactions found")
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}
