import Foundation

extension Date {
    /// "at 1:40 PM" today, "yesterday", or "on 12 Jan".
    func spoken(from now: Date) -> String {
        if Calendar.current.isDate(self, inSameDayAs: now) { return "at \(formatted(date: .omitted, time: .shortened))" }
        if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now), Calendar.current.isDate(self, inSameDayAs: yesterday) { return "yesterday" }
        return "on \(formatted(.dateTime.day().month()))"
    }
}

/// A time of day from minutes after midnight.
func clock(_ minutes: Int) -> String {
    Calendar.current.startOfDay(for: .now).addingTimeInterval(Double(minutes) * 60).formatted(date: .omitted, time: .shortened)
}
