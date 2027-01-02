import Foundation

extension Entry {
    /// Money that moved without us knowing who or what it was for.
    var isOpen: Bool {
        kind == .received && name == nil || kind == .paid && purpose == nil && goal == nil
    }
}

extension Ledger {
    /// What still needs an answer from the last week, newest first.
    func questions(now: Date = .now) -> [Entry] {
        entries.filter { $0.isOpen && $0.date > now.addingTimeInterval(-7 * 86_400) }.sorted { $0.date > $1.date }
    }

    /// What happened today, and older payments that were saved today. Newest first.
    func today(now: Date = .now, calendar: Calendar = .current) -> [Entry] {
        entries.filter { calendar.isDate($0.added ?? $0.date, inSameDayAs: now) }.sorted { ($0.added ?? $0.date) > ($1.added ?? $1.date) }
    }

    /// One list a day, newest first.
    func days(calendar: Calendar = .current) -> [Day] {
        Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
            .map { Day(date: $0.key, entries: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.date > $1.date }
    }
}
