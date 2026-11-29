import SwiftUI
import Charts

/// Monthly spending by category, derived from the transactions.
struct InsightsScreen: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var settings: SettingsStore
    @State private var monthOffset = 0

    private var month: Date {
        TxGrouping.monthStart(offset: monthOffset)
    }

    private var spend: [CategorySpend] {
        TxGrouping.spendByCategory(settings.transactions, month: month)
    }

    private var total: Decimal {
        spend.reduce(Decimal(0)) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    MonthSelector(selection: $monthOffset)
                    InsightsSummaryCard(spend: spend, total: total, showDelta: monthOffset == 0)
                    if !spend.isEmpty {
                        CategoryBreakdown(spend: spend, total: total)
                    }
                }
                .padding(Theme.spacing)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Insights")
        }
    }
}

private struct MonthSelector: View {
    @Binding var selection: Int

    private func label(for offset: Int) -> String {
        TxGrouping.monthStart(offset: offset).formatted(.dateTime.month(.wide))
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach([2, 1, 0], id: \.self) { offset in
                FilterChip(title: label(for: offset), isSelected: selection == offset) {
                    withAnimation(.easeOut(duration: 0.2)) { selection = offset }
                }
            }
            Spacer(minLength: 0)
        }
    }
}

private struct InsightsSummaryCard: View {
    let spend: [CategorySpend]
    let total: Decimal
    let showDelta: Bool

    private var deltaText: String {
        let value = DemoData.insightsDeltaPercent
        let sign = value > 0 ? "+" : ""
        return sign + String(value) + "% vs last month"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total spent")
                        .sectionCaption()
                    Text(Theme.money(total))
                        .font(.title.weight(.light))
                        .monospacedDigit()
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                Spacer(minLength: 8)
                if showDelta {
                    Pill(text: deltaText, symbol: "arrow.down.right")
                }
            }
            if spend.isEmpty {
                Text("No spending in this month")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                CategoryDonut(spend: spend, total: total)
                    .frame(height: 220)
            }
        }
        .lumenCard()
    }
}

private struct CategoryDonut: View {
    let spend: [CategorySpend]
    let total: Decimal

    private func shade(for item: CategorySpend) -> Color {
        let index: Int = spend.firstIndex(where: { $0.id == item.id }) ?? 0
        return Theme.chartShade(index)
    }

    var body: some View {
        ZStack {
            Chart(spend) { item in
                SectorMark(
                    angle: .value("Amount", item.value),
                    innerRadius: .ratio(0.72),
                    angularInset: 1.5
                )
                .foregroundStyle(shade(for: item))
                .cornerRadius(2)
            }
            VStack(spacing: 2) {
                Text("Total")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                Text(Theme.moneyShort(total))
                    .font(.title3.weight(.regular))
                    .monospacedDigit()
                    .foregroundStyle(Theme.textPrimary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Spending by category")
    }
}

private struct CategoryBreakdown: View {
    let spend: [CategorySpend]
    let total: Decimal

    private func shade(for item: CategorySpend) -> Color {
        let index: Int = spend.firstIndex(where: { $0.id == item.id }) ?? 0
        return Theme.chartShade(index)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("By category")
            VStack(spacing: 0) {
                ForEach(spend) { item in
                    CategoryBreakdownRow(item: item, total: total, tint: shade(for: item))
                    if item.id != spend.last?.id {
                        Divider()
                            .overlay(Theme.separator)
                            .padding(.leading, 64)
                    }
                }
            }
            .lumenSurface()
        }
    }
}

private struct CategoryBreakdownRow: View {
    let item: CategorySpend
    let total: Decimal
    let tint: Color

    private var share: Double {
        let whole = total.asDouble
        guard whole > 0 else { return 0 }
        return item.value / whole
    }

    private var percentText: String {
        String(Int((share * 100).rounded())) + "%"
    }

    var body: some View {
        HStack(spacing: 14) {
            CategoryIcon(category: item.category, size: 34)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(item.category.title)
                        .font(.body)
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Text(Theme.money(item.amount))
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.textPrimary)
                }
                HStack(spacing: 10) {
                    ShareBar(share: share, tint: tint)
                    Text(percentText)
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 40, alignment: .trailing)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

private struct ShareBar: View {
    let share: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.separator)
                Capsule()
                    .fill(tint)
                    .frame(width: proxy.size.width * CGFloat(min(max(share, 0), 1)))
            }
        }
        .frame(height: 4)
    }
}
