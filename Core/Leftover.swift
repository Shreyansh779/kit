import Foundation

/// What will be left of a day's money in the evening if nothing else happens.
struct Leftover: Equatable, Sendable {
    let evening: Date
    let amount: Int
}

extension Ledger {
    /// The first kit that still needs money.
    var goalToFill: Goal? { goals.first { purchase(of: $0) == nil && !progress($0).isDone } }

    /// What is left of this day's money, and not more than the kit still needs.
    func leftover(on day: Date, calendar: Calendar = .current) -> Int {
        let left = max(0, leftToday(now: day, calendar: calendar))
        guard let goalToFill else { return left }
        return min(left, goalToFill.price - progress(goalToFill).saved)
    }

    /// The coming seven evenings on which there is something worth a reminder.
    func leftovers(from now: Date = .now, calendar: Calendar = .current) -> [Leftover] {
        guard started != nil, let time = nudges?.leftover else { return [] }
        return (0..<7).compactMap { day in
            guard let date = calendar.date(byAdding: .day, value: day, to: now),
                  let evening = calendar.date(bySettingHour: time / 60, minute: time % 60, second: 0, of: date), evening > now
            else { return nil }
            let amount = leftover(on: evening, calendar: calendar)
            return amount < 10_00 ? nil : Leftover(evening: evening, amount: amount)
        }
    }

    /// How many days in a row before this one had money put into a kit.
    func streak(before day: Date, calendar: Calendar = .current) -> Int {
        let days = Set(entries.filter { $0.kind == .saved }.map { calendar.startOfDay(for: $0.date) })
        var count = 0
        while let earlier = calendar.date(byAdding: .day, value: -count - 1, to: calendar.startOfDay(for: day)), days.contains(earlier) { count += 1 }
        return count
    }

    /// Puts what was left on that day into the kit. Gives the amount, or nil when nothing was left after all.
    mutating func saveLeftover(_ amount: Int, from day: Date, calendar: Calendar = .current) -> Int? {
        let amount = min(amount, leftover(on: day, calendar: calendar)) / 100 * 100
        guard amount > 0, let goalToFill else { return nil }
        add(Entry(kind: .saved, amount: amount, date: day, goal: goalToFill.id))
        return amount
    }
}
