import Foundation

/// The month a date is in, and how much of it is left.
private struct Month {
    let start: Date
    let end: Date
    let today: Date
    let tomorrow: Date
    let calendar: Calendar

    init(_ now: Date, _ calendar: Calendar) {
        today = calendar.startOfDay(for: now)
        tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? now
        start = calendar.dateInterval(of: .month, for: now)?.start ?? today
        end = calendar.date(byAdding: .month, value: 1, to: start) ?? now
        self.calendar = calendar
    }

    func days(from date: Date) -> Int {
        max(1, calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: end).day ?? 1)
    }

    func contains(_ date: Date) -> Bool { date >= start && date < end }
}

extension Ledger {
    /// What is free for today: this month's money, less what went before today, split over the days that are left,
    /// less what already went today. Below zero when today is overspent.
    func leftToday(now: Date = .now, calendar: Calendar = .current) -> Int {
        let month = Month(now, calendar)
        var money = budget, first = month.start
        // In the first month only the days since setup count.
        if let started, month.contains(started) {
            first = calendar.startOfDay(for: started)
            money = budget * month.days(from: started) / month.days(from: month.start)
        }
        // Not what came after that day, because an evening reminder can be answered days later.
        let used = entries.filter { $0.usesBudget && $0.date >= first && $0.date < month.tomorrow }
        let today = used.filter { $0.date >= month.today }.total
        let share = (money - (used.total - today)) / month.days(from: now)
        return share / 100 * 100 - today
    }

    func leftLine(now: Date = .now, calendar: Calendar = .current) -> String {
        let left = leftToday(now: now, calendar: calendar)
        if left < 0 { return "You are \(rupees(-left)) over for today." }
        return left < 100 ? "Nothing left for today. More tomorrow." : "You have \(rupees(left)) left for today."
    }

    /// What a month's money comes to on one day, the same as on Home. Says how long the month is, because people count with 30 days.
    static func dayLine(for budget: Int, now: Date = .now, calendar: Calendar = .current) -> String {
        let month = Month(now, calendar), days = month.days(from: month.start)
        return "That’s \(rupees(budget / days / 100 * 100)) a day. \(now.formatted(.dateTime.month(.wide))) has \(days) days."
    }

    /// This month's spending, biggest first.
    func spending(now: Date = .now, calendar: Calendar = .current) -> [Spending] {
        let month = Month(now, calendar)
        let paid = entries.filter { $0.kind == .paid && $0.goal == nil && month.contains($0.date) }
        return Dictionary(grouping: paid) { $0.purpose ?? .other }
            .map { Spending(purpose: $0.key, entries: $0.value) }
            .sorted { ($0.total, $1.purpose.rawValue) > ($1.total, $0.purpose.rawValue) }
    }

    /// Whether a payment was saved in the last few minutes, so there is no need to ask about it.
    func paidJustNow(_ now: Date = .now) -> Bool {
        entries.contains { $0.kind == .paid && !$0.gap && abs(now.timeIntervalSince($0.date)) < 300 }
    }
}
