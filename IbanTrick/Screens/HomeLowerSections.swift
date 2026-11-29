import SwiftUI
import Charts

/// Outflows per day for the last 7 days.
struct WeeklySpendCard: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore

    private var days: [DailySpend] {
        TxGrouping.weeklyOutflows(settings.transactions)
    }

    private var total: Decimal {
        TxGrouping.outflow(settings.transactions, lastDays: 7)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("This week")
                        .sectionCaption()
                    Text(Theme.money(total))
                        .font(.title2.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(Theme.textPrimary)
                }
                Spacer()
                Text("spent")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
            }
            WeeklyBarChart(days: days)
                .frame(height: 130)
        }
        .lumenCard()
    }
}

private struct WeeklyBarChart: View {
    let days: [DailySpend]

    var body: some View {
        Chart(days) { day in
            BarMark(
                x: .value("Day", day.label),
                y: .value("Spent", day.amount)
            )
            .foregroundStyle(day.isToday ? Theme.accent : Theme.accent.opacity(0.35))
            .cornerRadius(5)
        }
        .chartYAxis(.hidden)
        .accessibilityLabel("Spending per day this week")
    }
}

/// Fixed demo savings pots with progress rings.
struct SavingsPotsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Savings pots")
            HStack(alignment: .top, spacing: 12) {
                ForEach(DemoData.pots) { pot in
                    PotTile(pot: pot)
                }
            }
        }
    }
}

private struct PotTile: View {
    let pot: SavingsPot

    private var percent: Int {
        Int((pot.progress * 100).rounded())
    }

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                ProgressRing(progress: pot.progress, lineWidth: 6)
                Image(systemName: pot.symbol)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
            .frame(width: 58, height: 58)
            Text(pot.name)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Text(Theme.moneyShort(pot.saved))
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.textPrimary)
            Text(String(percent) + "% of " + Theme.moneyShort(pot.goal))
                .font(.caption2)
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
        .lumenSurface()
        .accessibilityElement(children: .combine)
    }
}

/// Latest transactions grouped by day, with a link to the full list.
struct RecentActivitySection: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore

    private var sections: [DaySection] {
        let latest = settings.transactions.sorted { $0.date > $1.date }.prefix(6)
        return TxGrouping.byDay(Array(latest))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("Recent activity") {
                NavigationLink {
                    TransactionsScreen()
                } label: {
                    Text("See all")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            VStack(alignment: .leading, spacing: 18) {
                ForEach(sections) { section in
                    DaySectionView(section: section, showTotal: false)
                }
            }
        }
    }
}
