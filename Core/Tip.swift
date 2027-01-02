import Foundation

/// One small thing to skip this week, worked out from where the money went.
struct Tip: Equatable, Sendable {
    let shop: String
    let skip: Int
    let keeps: Int
    /// Minutes after midnight, half an hour before the usual visit.
    let remindAt: Int

    var title: String {
        skip == 1 ? "Skip \(shop) once this week" : "Skip \(shop) \(skip == 2 ? "twice" : "\(inWords(skip)) times") this week"
    }
}

extension Ledger {
    /// What a price means in days of money and parts of the kit, to think twice about it.
    func weigh(_ price: Int) -> String {
        let days = budget > 0 ? price * 30 / budget : 0
        let cost = days < 1 ? "less than a day of your money" : "\(inWords(days)) \(days == 1 ? "day" : "days") of your money"
        guard let goalToFill, case let parts = price * 10 / goalToFill.price, parts > 0 else { return "That’s \(cost)." }
        return "That’s \(cost), or \(inWords(parts)) \(parts == 1 ? "part" : "parts") of your \(goalToFill.name) kit."
    }

    /// Needs a place that was paid at least three times in the last 30 days. Travel and bills are left alone.
    func tip(now: Date = .now, calendar: Calendar = .current) -> Tip? {
        let recent = entries.filter {
            $0.kind == .paid && $0.goal == nil && $0.name != nil
                && ![.travel, .bills].contains($0.purpose) && $0.date > now.addingTimeInterval(-30 * 86_400)
        }
        let visits = Dictionary(grouping: recent) { $0.name?.lowercased() }.values
            .filter { $0.count >= 3 }
            .max { $0.total < $1.total }
        guard let visits, let shop = visits.last?.name else { return nil }
        let average = visits.total / visits.count
        let skip = visits.count >= 8 ? 2 : 1
        let times = visits.map { calendar.component(.hour, from: $0.date) * 60 + calendar.component(.minute, from: $0.date) }.sorted()
        return Tip(shop: shop, skip: skip, keeps: max(100, skip * average / 1000 * 1000), remindAt: max(0, times[times.count / 2] / 30 * 30 - 30))
    }
}
