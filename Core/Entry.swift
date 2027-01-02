import Foundation

/// One thing that happened to the money.
struct Entry: Codable, Identifiable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable { case paid, received, saved }

    var id = UUID()
    var kind: Kind
    var amount: Int
    var date: Date
    /// The shop or the person. Nil until it is known.
    var name: String?
    /// What a payment was for. Nil until it is known.
    var purpose: Purpose?
    /// The kit this money was saved into, or the kit this payment was saved for.
    var goal: UUID?
    /// The bank's own number for the payment, to spot repeats.
    var reference: String?
    /// Saved from extra money, so it doesn't use up the monthly budget.
    var extra = false
    /// Found by a balance check: money that moved without the app knowing.
    var gap = false
    /// When an older payment was saved. Nil when it was saved on its own day.
    var added: Date?

    /// How much the bank balance moved.
    var change: Int {
        switch kind {
        case .paid: -amount
        case .received: amount
        case .saved: 0
        }
    }

    /// Spending and everyday saving both use up the month's money.
    var usesBudget: Bool {
        kind == .paid && goal == nil || kind == .saved && !extra
    }

    /// The same payment seen twice, such as a second double-tap on one screen.
    func repeats(_ other: Entry) -> Bool {
        guard kind == other.kind, amount == other.amount, kind != .saved, !gap, !other.gap else { return false }
        if let reference, let theirs = other.reference { return reference == theirs }
        return name?.lowercased() == other.name?.lowercased() && abs(date.timeIntervalSince(other.date)) < 600
    }

    /// An amount typed without a name, which this payment now explains.
    func explains(_ typed: Entry) -> Bool {
        kind == typed.kind && amount == typed.amount && name != nil && typed.name == nil
            && typed.reference == nil && !typed.gap && abs(date.timeIntervalSince(typed.date)) < 3600
    }
}

extension Sequence where Element == Entry {
    var total: Int { reduce(0) { $0 + $1.amount } }
}
