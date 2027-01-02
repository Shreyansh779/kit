import Foundation

/// What will be left of a day's money in the evening if nothing else happens.
struct Leftover: Equatable, Sendable {
    let evening: Date
    let amount: Int
    /// The part of it that the kit still needs.
    let fits: Int
}

extension Ledger {
    /// The first kit that still needs money.
    var goalToFill: Goal? { goals.first(where: needsMoney) }

    func needsMoney(_ goal: Goal) -> Bool { purchase(of: goal) == nil && !progress(goal).isDone }

    /// The coming seven evenings on which there is something worth a reminder.
    func leftovers(from now: Date = .now, calendar: Calendar = .current) -> [Leftover] {
        guard started != nil, let time = nudges?.leftover else { return [] }
        return (0..<7).compactMap { day in
            guard let date = calendar.date(byAdding: .day, value: day, to: now),
                  let evening = calendar.date(bySettingHour: time / 60, minute: time % 60, second: 0, of: date), evening > now
            else { return nil }
            let amount = leftToday(now: evening, calendar: calendar)
            return amount < 10_00 ? nil : Leftover(evening: evening, amount: amount, fits: goalToFill.map { fitting(amount, into: $0) } ?? 0)
        }
    }

    /// How many days in a row before this one had money put into a kit.
    func streak(before day: Date, calendar: Calendar = .current) -> Int {
        let days = Set(entries.filter { $0.kind == .saved }.map { calendar.startOfDay(for: $0.date) })
        var count = 0
        while let earlier = calendar.date(byAdding: .day, value: -count - 1, to: calendar.startOfDay(for: day)), days.contains(earlier) { count += 1 }
        return count
    }

    /// Puts what was left on that day into a kit. Gives the amount, or nil when nothing was left after all.
    mutating func saveLeftover(_ amount: Int, from day: Date, into goal: Goal, calendar: Calendar = .current) -> Int? {
        let amount = fitting(min(amount, leftToday(now: day, calendar: calendar)), into: goal) / 100 * 100
        guard amount > 0 else { return nil }
        add(Entry(kind: .saved, amount: amount, date: day, goal: goal.id))
        return amount
    }

    private func fitting(_ amount: Int, into goal: Goal) -> Int { min(amount, goal.price - progress(goal).saved) }
}
