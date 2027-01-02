import Foundation

/// Everything the app knows, saved as one file on the phone.
struct Ledger: Codable, Equatable, Sendable {
    var balance = 0
    /// When the balance was last read from the bank or typed in.
    var checked: Date?
    /// Money to use in a month, spending and saving together.
    var budget = 0
    /// Nil until the first setup is finished.
    var started: Date?
    var entries: [Entry] = []
    /// The first one that isn't bought yet is the one on Home.
    var goals: [Goal] = []
    /// From the first version, which only remembered this one.
    var usedDoubleTap = false
    /// When each shortcut last ran, and which ones someone says are made.
    var runs: [String: Date]?
    var made: Set<String>?
    /// Minutes after midnight for the evening balance reminder. Nil when it is off.
    var eveningCheck: Int?
    /// Until when the reminder for the current tip runs.
    var tipUntil: Date?
    /// Nil until someone has answered whether they want reminders.
    var nudges: Nudges?
    /// How many kits there were when the goals last looked for theirs.
    var kits: Int?

    /// The entry as it was kept, or nil when this payment is already here.
    @discardableResult
    mutating func add(_ entry: Entry) -> Entry? {
        guard !entries.contains(where: entry.repeats) else { return nil }
        if let index = entries.firstIndex(where: entry.explains) {
            entries[index].name = entry.name
            entries[index].reference = entry.reference
            entries[index].purpose = entries[index].purpose ?? entry.purpose
            return entries[index]
        }
        move(by: entry.change, at: entry.date)
        entries.append(entry)
        return entry
    }

    mutating func update(_ entry: Entry) {
        guard let old = entries.first(where: { $0.id == entry.id }) else { return }
        if !old.gap { move(by: entry.change - old.change, at: old.date) }
        // Looked up again, because moving the balance can remove a gap.
        if let index = entries.firstIndex(where: { $0.id == entry.id }) { entries[index] = entry }
    }

    mutating func remove(_ id: Entry.ID) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        let old = entries.remove(at: index)
        if !old.gap { move(by: -old.change, at: old.date) }
    }

    /// Takes the balance the bank shows. Money we didn't know about becomes one entry. Returns the difference.
    @discardableResult
    mutating func check(_ shown: Int, at now: Date) -> Int {
        let gap = shown - balance
        let isNews = checked != nil && abs(gap) >= 100
        if isNews {
            entries.append(Entry(kind: gap > 0 ? .received : .paid, amount: abs(gap), date: now, gap: true))
        }
        balance = shown
        checked = now
        return isNews ? gap : 0
    }

    /// New money moves the balance. Anything older than the last check was already in that balance,
    /// so it explains part of the gap found then instead.
    private mutating func move(by change: Int, at date: Date) {
        guard let checked, date < checked else { balance += change; return }
        // What happened before setup was in the very first balance.
        if let started, date < started { return }
        guard change != 0, let index = entries.firstIndex(where: { $0.gap && $0.date >= date }) else { return }
        let left = entries[index].change - change
        if left == 0 {
            entries.remove(at: index)
        } else {
            entries[index].kind = left > 0 ? .received : .paid
            entries[index].amount = abs(left)
        }
    }

    func progress(_ goal: Goal) -> KitProgress {
        KitProgress(saved: entries.filter { $0.kind == .saved && $0.goal == goal.id }.total, price: goal.price)
    }

    /// The payment that bought it. Nil while it is still being saved for.
    func purchase(of goal: Goal) -> Entry? {
        entries.first { $0.kind == .paid && $0.goal == goal.id }
    }

    /// The kit on Home.
    var currentGoal: Goal? { goals.first { purchase(of: $0) == nil } }

    /// Kits this payment could be for: enough was saved, and it costs at least half of what the kit was meant to.
    func goals(for payment: Entry) -> [Goal] {
        goals.filter { goal in
            let buyer = purchase(of: goal)
            return buyer?.id == payment.id || buyer == nil && payment.amount * 2 >= goal.price && payment.amount <= progress(goal).saved
        }
    }

    /// Money saved for it is free to use again.
    mutating func remove(_ goal: Goal) {
        goals.removeAll { $0.id == goal.id }
        entries.removeAll { $0.kind == .saved && $0.goal == goal.id }
    }

    /// Puts a kit on Home.
    mutating func showFirst(_ goal: Goal) {
        goals.removeAll { $0.id == goal.id }
        goals.insert(goal, at: 0)
    }

    /// Goals that had to make do with the piggy bank look again when an update brings more kits.
    /// Only then, so a piggy bank picked by hand stays.
    mutating func lookForKits(outOf count: Int, pick: (String) -> String?) {
        guard kits != count else { return }
        kits = count
        for index in goals.indices where goals[index].kit == "piggy bank" {
            goals[index].kit = pick(goals[index].name) ?? "piggy bank"
        }
    }

    /// What this shop was for last time, or a guess from its name.
    func purpose(for shop: String) -> Purpose? {
        let known = entries.last { $0.purpose != nil && $0.name?.lowercased() == shop.lowercased() }
        return known?.purpose ?? Purpose.guess(shop)
    }
}
