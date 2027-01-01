import Foundation

/// What came of a screenshot or a typed amount, in words a shortcut can show.
struct Receipt: Equatable, Sendable {
    var message: String
    /// The saved payment, when it isn't clear yet what it was for.
    var unsure: Entry?
}

extension Ledger {
    mutating func take(_ screen: Screen?, now: Date = .now) -> Receipt {
        switch screen {
        case .paid(let payment):
            let entry = Entry(kind: .paid, amount: payment.amount, date: payment.date ?? now, name: payment.name,
                              purpose: payment.name.flatMap { purpose(for: $0) }, reference: payment.reference)
            let what = rupees(payment.amount) + (payment.name.map { " to \($0)" } ?? "")
            guard let kept = add(entry) else { return Receipt(message: "You already saved \(what), so it won’t count twice.") }
            return Receipt(message: "\(what). \(leftLine(now: now))", unsure: kept.purpose == nil ? kept : nil)
        case .received(let payment):
            let entry = Entry(kind: .received, amount: payment.amount, date: payment.date ?? now, name: payment.name, reference: payment.reference)
            let what = rupees(payment.amount) + (payment.name.map { " from \($0)" } ?? "")
            return Receipt(message: add(entry) == nil ? "You already saved \(what)." : "\(what) came in.")
        case .balance(let amount):
            let gap = check(amount, at: now)
            let message = gap == 0 ? "You have \(rupees(amount)). All of it adds up."
                : gap > 0 ? "\(rupees(gap)) came in that I didn’t know about. Open Kit to say who sent it."
                : "\(rupees(-gap)) went out that I didn’t know about. Open Kit to say what it was for."
            return Receipt(message: message)
        case .notDone:
            return Receipt(message: "That payment didn’t go through, so nothing was saved.")
        case .noAmount:
            return Receipt(message: "I couldn’t read the amount on that screen. You can add it by hand in Kit.")
        case nil:
            return Receipt(message: "I couldn’t find a payment on that screen. You can add it by hand in Kit.")
        }
    }
}
