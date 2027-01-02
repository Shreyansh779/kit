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
            let day = olderDay(payment.date, now: now)
            let entry = Entry(kind: .paid, amount: payment.amount, date: payment.date ?? now, name: payment.name,
                              purpose: payment.name.flatMap { purpose(for: $0) }, reference: payment.reference, added: day == nil ? nil : now)
            let what = rupees(payment.amount) + (payment.name.map { " to \($0)" } ?? "")
            let under = day.map { " under \($0)" } ?? ""
            let before = leftToday(now: now)
            guard let kept = add(entry) else { return Receipt(message: "You already saved \(what)\(under), so it won’t count twice.") }
            let left = day != nil && leftToday(now: now) == before ? "What’s left for today stays the same." : leftLine(now: now)
            return Receipt(message: "\(what) is saved\(under). \(left)", unsure: kept.purpose == nil ? kept : nil)
        case .received(let payment):
            let day = olderDay(payment.date, now: now)
            let entry = Entry(kind: .received, amount: payment.amount, date: payment.date ?? now, name: payment.name,
                              reference: payment.reference, added: day == nil ? nil : now)
            let what = rupees(payment.amount) + (payment.name.map { " from \($0)" } ?? "")
            return Receipt(message: add(entry) == nil ? "You already saved \(what)." : "\(what) came in\(day.map { " on \($0)" } ?? "").")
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

    /// Nil for a payment from today.
    private func olderDay(_ date: Date?, now: Date) -> String? {
        date.flatMap { Calendar.current.isDate($0, inSameDayAs: now) ? nil : $0.formatted(.dateTime.day().month(.wide)) }
    }

    /// Takes the answer to "Did you just pay?", such as "80" or "80 chai".
    mutating func take(answer: String, at date: Date) -> Receipt {
        let numbers = answer.matches(of: /\d[\d,]*(?:\.\d+)?/)
        guard numbers.count < 2 else { return Receipt(message: "Which of those numbers is the amount? Tap to add the payment by hand.") }
        guard let digits = numbers.first, let amount = paise(String(digits.output)) else {
            return Receipt(message: "I couldn’t find an amount in that. Tap to add the payment by hand.")
        }
        let words = (answer[..<digits.range.lowerBound] + " " + answer[digits.range.upperBound...])
            .split { !$0.isLetter && !$0.isNumber && !"&'’-".contains($0) }
            .drop { ["rs", "inr", "rupees", "for", "to", "on"].contains($0.lowercased()) }
            .joined(separator: " ")
        let name = words.isEmpty ? nil : words.prefix(1).uppercased() + words.dropFirst()
        // An answer can come hours later, when the payment was saved some other way.
        if let twin = entries.first(where: { $0.kind == .paid && !$0.gap && $0.amount == amount && abs($0.date.timeIntervalSince(date)) < 3600 }) {
            return Receipt(message: "You already saved \(rupees(amount))\(twin.name.map { " to \($0)" } ?? ""). If this was another one, tap to add it.")
        }
        add(Entry(kind: .paid, amount: amount, date: date, name: name, purpose: name.flatMap { purpose(for: $0) }))
        return Receipt(message: "\(rupees(amount)) saved. \(leftLine(now: date))")
    }
}
