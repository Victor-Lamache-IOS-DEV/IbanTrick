import Foundation

extension Decimal {
    /// For Swift Charts, which plots Double.
    var asDouble: Double {
        NSDecimalNumber(decimal: self).doubleValue
    }
}

/// Transactions of one calendar day, newest first.
struct DaySection: Identifiable {
    let id: Date
    let title: String
    let items: [Transaction]

    var total: Decimal {
        items.reduce(Decimal(0)) { $0 + $1.amount }
    }
}

/// Outflow of one day, for the weekly bar chart.
struct DailySpend: Identifiable {
    let id: Date
    let label: String
    let amount: Double
    let isToday: Bool
}

/// Outflow of one category over a period.
struct CategorySpend: Identifiable {
    let category: TxCategory
    let amount: Decimal

    var id: String { category.rawValue }
    var value: Double { amount.asDouble }
}

/// Pure derivations from the transaction list. Nothing is stored.
enum TxGrouping {
    static func dayTitle(_ day: Date, calendar: Calendar = .current) -> String {
        if calendar.isDateInToday(day) { return "Today" }
        if calendar.isDateInYesterday(day) { return "Yesterday" }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    static func byDay(_ transactions: [Transaction], calendar: Calendar = .current) -> [DaySection] {
        let grouped: [Date: [Transaction]] = Dictionary(grouping: transactions) { tx in
            calendar.startOfDay(for: tx.date)
        }
        let days: [Date] = grouped.keys.sorted(by: >)
        return days.map { day in
            let items: [Transaction] = (grouped[day] ?? []).sorted { $0.date > $1.date }
            return DaySection(id: day, title: dayTitle(day, calendar: calendar), items: items)
        }
    }

    /// Outflows per day for the last 7 days, oldest first.
    static func weeklyOutflows(_ transactions: [Transaction], now: Date = Date(), calendar: Calendar = .current) -> [DailySpend] {
        let today = calendar.startOfDay(for: now)
        var result: [DailySpend] = []
        for offset in stride(from: 6, through: 0, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            var total = Decimal(0)
            for tx in transactions where tx.amount < 0 && calendar.isDate(tx.date, inSameDayAs: day) {
                total += -tx.amount
            }
            let label = day.formatted(.dateTime.weekday(.abbreviated))
            result.append(DailySpend(id: day, label: label, amount: total.asDouble, isToday: offset == 0))
        }
        return result
    }

    /// Sum of inflows over the last `days` days.
    static func inflow(_ transactions: [Transaction], lastDays days: Int, now: Date = Date()) -> Decimal {
        let start = now.addingTimeInterval(-Double(days) * 86_400)
        return transactions
            .filter { $0.amount > 0 && $0.date >= start && $0.date <= now }
            .reduce(Decimal(0)) { $0 + $1.amount }
    }

    /// Sum of outflows (positive number) over the last `days` days.
    static func outflow(_ transactions: [Transaction], lastDays days: Int, now: Date = Date()) -> Decimal {
        let start = now.addingTimeInterval(-Double(days) * 86_400)
        return transactions
            .filter { $0.amount < 0 && $0.date >= start && $0.date <= now }
            .reduce(Decimal(0)) { $0 - $1.amount }
    }

    /// Start of the month `offset` months before `now`.
    static func monthStart(offset: Int, now: Date = Date(), calendar: Calendar = .current) -> Date {
        let comps = calendar.dateComponents([.year, .month], from: now)
        let thisMonth = calendar.date(from: comps) ?? now
        return calendar.date(byAdding: .month, value: -offset, to: thisMonth) ?? thisMonth
    }

    /// Outflows of the month containing `month`, by category, largest first.
    static func spendByCategory(_ transactions: [Transaction], month: Date, calendar: Calendar = .current) -> [CategorySpend] {
        var totals: [TxCategory: Decimal] = [:]
        for tx in transactions where tx.amount < 0 && calendar.isDate(tx.date, equalTo: month, toGranularity: .month) {
            let category = TxCategory.infer(merchant: tx.merchant, amount: tx.amount)
            totals[category, default: Decimal(0)] += -tx.amount
        }
        let items: [CategorySpend] = totals.map { CategorySpend(category: $0.key, amount: $0.value) }
        return items.sorted { $0.amount > $1.amount }
    }
}
