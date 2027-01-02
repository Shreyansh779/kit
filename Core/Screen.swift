import Foundation

/// What a UPI app's screen says.
enum Screen: Equatable, Sendable {
    struct Payment: Equatable, Sendable {
        var amount: Int
        var name: String?
        var reference: String?
        var date: Date?
    }

    case paid(Payment)
    case received(Payment)
    case balance(Int)
    /// Failed or still waiting, so no money moved yet.
    case notDone
    /// A payment or a balance whose amount couldn't be read.
    case noAmount

    /// The amount is only given when the person had to type it.
    init?(_ lines: [ScreenLine], amount typed: Int? = nil, now: Date = .now) {
        let all = lines.map { $0.text.lowercased() }
        func says(_ phrases: String...) -> Bool { all.contains { text in phrases.contains { text.contains($0) } } }

        if says("payment failed", "transaction failed", "transfer failed", "payment declined", "payment pending", "transaction pending", "payment processing", "unsuccessful") {
            self = .notDone
            return
        }

        let line = Self.amountLine(in: lines)
        let amount = typed ?? line.flatMap { Self.amount(in: $0.text) }
        let firstSide = all.lazy.compactMap { $0.firstMatch(of: /^(to|from)(?![a-z])/)?.1 }.first
        // "Check bank balance" is a button, on pages that show other amounts.
        let isBalance = all.contains { $0.contains(/(?:available|account|bank|your|current) balance|balance:|balance is/) && !$0.contains(/check|view/) }
        // Checking the balance can be "successful" too.
        let wentWell = says("payment success", "transaction success", "transfer success")
            || says("completed", "successful") && (!isBalance || firstSide != nil)
        let cameIn = says("received from", "you received", "money received", "payment received", "credited to")
            || wentWell && firstSide == "from"
        let wentOut = says("paid to", "paid success", "sent to", "money sent", "sent success", "you paid", "debited from") || wentWell

        // Fave has no words for it. On its page with the details, money that came in is green.
        let isDetails = says("transaction details")
        let isFave = !cameIn && !wentOut && says("split") && (isDetails || says("@"))
            && !says("paying", "pay now", "pay using", "add a note")
        if isFave, all.contains(where: { $0.contains(/\b(?:failed|pending|declined|processing|cancelled|expired)\b/) }) {
            self = .notDone
            return
        }

        let isPayment = cameIn || wentOut || isFave
        guard isPayment || isBalance else { return nil }
        guard let amount else {
            self = .noAmount
            return
        }
        guard isPayment else {
            self = .balance(amount)
            return
        }
        let payment = Payment(
            amount: amount,
            name: isFave ? line.flatMap { Self.name(beside: $0, in: lines) } : Self.name(after: cameIn ? "from" : "to", in: lines.map(\.text)),
            reference: Self.reference(in: lines),
            date: Self.date(in: lines, now: now)
        )
        self = cameIn || isFave && isDetails && line?.isGreen == true ? .received(payment) : .paid(payment)
    }

    /// The line with the tallest amount with a rupee sign. Nil when it isn't clear, so that a wrong one is never saved.
    private static func amountLine(in lines: [ScreenLine]) -> ScreenLine? {
        let amounts = lines.filter {
            ($0.text.contains("₹") || amount(in: $0.text) != nil)
                && !$0.text.contains(/\b(?:cashback|rewards?|win|won|off|offers?|up ?to|vouchers?|coupons?)\b/.ignoresCase())
        }
        // A taller amount below the first one may be an advert.
        guard let tallest = amounts.max(by: { $0.box.height < $1.box.height }),
              amount(in: tallest.text) == amount(in: amounts[0].text) else { return nil }
        // A much bigger number without a sign is the real amount, and its first digit may be the sign.
        let isHidden = lines.contains { $0.box.height > tallest.box.height * 1.5 && $0.text.contains(/^\W*\w?\s?[0-9][0-9,.]*$/) }
        return isHidden ? nil : tallest
    }

    /// Nil for "₹1.250", which is a misread ₹1,250 and not ₹1.25.
    static func amount(in text: String) -> Int? {
        text.firstMatch(of: /(?:₹|\brs\.?|\binr)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)(?![.,]?[0-9])/.ignoresCase()).flatMap { paise(String($0.1)) }
    }

    /// "Paid to Corner Juice", "To: Corner Juice", or "Paid to" with the name further down.
    static func name(after word: String, in lines: [String]) -> String? {
        for (index, line) in lines.enumerated() {
            let words = line.split(separator: " ")
            guard let at = words.firstIndex(where: { $0.lowercased().trimmingCharacters(in: .punctuationCharacters) == word }) else { continue }
            let before = words[..<at].map { $0.lowercased() }
            guard at == 0 || before.contains(where: { ["paid", "sent", "payment", "transfer", "transferred", "received", "money"].contains($0) }) else { continue }
            let rest = words[(at + 1)...].joined(separator: " ")
            for candidate in [rest] + lines[(index + 1)...].prefix(2) {
                if let name = tidy(candidate) { return name }
            }
        }
        return nil
    }

    /// On the same row as the amount, or the first one below it.
    private static func name(beside amount: ScreenLine, in lines: [ScreenLine]) -> String? {
        lines.lazy.filter { $0.box.midY < amount.box.maxY }.compactMap { tidy($0.text) }.first
    }

    /// Nil for phone numbers, UPI ids, amounts and one-letter pictures.
    private static func tidy(_ text: String) -> String? {
        var name = text
        if let extra = name.firstMatch(of: /\s(?:on|at)\s+[0-9].*|\s(?:via|using)\s.*/) { name.removeSubrange(extra.range) }
        name = name.split(separator: " ").filter { !$0.contains("@") }.joined(separator: " ")
            .trimmingCharacters(in: .punctuationCharacters.union(.whitespaces).union(.symbols))
        guard name.count(where: \.isLetter) >= 3, amount(in: name) == nil else { return nil }
        let shouts = name.count > 4 && name == name.uppercased()
        return String((shouts ? name.capitalized : name).prefix(40))
    }

    /// The 12-digit number that every UPI payment gets.
    private static func reference(in lines: [ScreenLine]) -> String? {
        for line in lines where !line.text.contains("+") {
            if let hit = line.text.firstMatch(of: /(?:^|\D)([0-9]{12})(?:\D|$)/), !hit.1.hasPrefix("91") { return String(hit.1) }
        }
        return nil
    }

    /// When the payment happened, for screens opened later from the UPI app's history.
    private static func date(in lines: [ScreenLine], now: Date) -> Date? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue) else { return nil }
        for line in lines where line.text.contains(/[A-Za-z]{3}/) && line.text.contains(/[0-9]/) {
            let whole = NSRange(line.text.startIndex..., in: line.text)
            guard var date = detector.firstMatch(in: line.text, range: whole)?.date else { continue }
            let hasTime = line.text.contains(":")
            // "18 Dec, 7:30 pm" read in January is last year's.
            if hasTime, date > now.addingTimeInterval(86_400), !line.text.contains(/20[0-9]{2}/) {
                date = Calendar.current.date(byAdding: .year, value: -1, to: date) ?? date
            }
            // Offers have dates too, but no times.
            guard date <= now, date > now.addingTimeInterval((hasTime ? -366 : -90) * 86_400) else { continue }
            // A date without a time comes out as noon. Today, the payment was just now.
            return Calendar.current.isDate(date, inSameDayAs: now) && !hasTime ? nil : date
        }
        return nil
    }
}

extension Screen.Payment {
    /// Money that came in, from a UPI app's notification. Nil for ads, bills, requests and anything else.
    /// Ads say "received" and "credited" too, so only a plain sentence counts. The balance check finds what this misses.
    init?(notification text: String) {
        guard let amount = Screen.amount(in: text) else { return nil }
        // With every amount down to "₹", the sentences below stay short.
        let said = text.replacing(/(?i)(?:₹|\brs\.?|\binr)\s*[0-9][0-9,]*(?:\.[0-9]+)?(?:\/-)?/, with: "₹")
        // "Ravi paid you ₹" or "received ₹ from Ravi". What follows is Ravi's own note, which can say anything.
        let named = said.firstMatch(of: /(?i)\b(?:sent|paid|transferred) (?:you ₹|₹ to your?\b)(?: (?!for\b)\w+){0,4}\??/)?.range
            ?? said.firstMatch(of: /(?i)(?:^|[^A-Za-z ] ?|\b(?:you(?:['’]ve| have)?(?: just)?|payment|money|amount|transfer|been|was|is|successfully) )received\b[^?]{0,60}\bfrom\b[^.!?\n]*\??/)?.range
        let nameless = [
            /(?i)(?:^|[^A-Za-z ] ?|\b(?:you(?:['’]ve| have)?(?: just)?|money|amount) )received\W{1,3}(?:a payment of )?₹(?! (?:this|for|towards|against)\b)/,
            /(?i)₹ (?:(?:has|been|was|is|successfully) )*(?:sent to you|received(?! (?:by|for|towards|against)\b))\b/,
            /(?i)₹[^.!?\n]{0,30}\b(?:credited|deposited|refunded) (?:in|to|into)\b[^.!?\n]{0,25}\b(?:account|acct|a\/c|bank)\b/,
            /(?i)\b(?:account|acct|a\/c)[^!?\n]{0,30}\bcredited (?:with|by|for) ₹/,
        ]
        guard named != nil || nameless.contains(where: { said.contains($0) }) else { return nil }
        let noise = [
            // Money that went out, isn't there yet, or was in an earlier notification (PhonePe sums them up later).
            /(?i)\b(?:transaction updates?|request\w*|debited|failed|declined|reversed|received by|your payment|from (?:your?|us)|(?:will|can|could|may|to) be|you(?:['’]ve| have)? (?:paid|sent|transferred)|(?:paid|sent) to (?!you)|(?:payment|order) of ₹[^.!?\n]{0,15}received(?!\sfrom))\b/,
            // Ads and bills.
            /(?i)\?|\bget ₹|\b(?:cash ?back|rewards?|offers?|vouchers?|coupons?|scratch|gift cards?|coins|points|claim|up ?to|loans?|approved|eligible|apply|instant(?:ly)?|minutes?|mins|win|won|earn|refer|off|bonus|gold|invest\w*|lakhs?|crores?|limit|worth|wallet|bills?|recharge|premium|emi|due)\b/,
        ]
        let sentence = said[..<(named?.upperBound ?? said.endIndex)]
        guard !noise.contains(where: { sentence.contains($0) }) else { return nil }
        self.init(amount: amount, name: Self.sender(in: text))
    }

    private static func sender(in text: String) -> String? {
        for line in text.split(separator: "\n") {
            let named = line.firstMatch(of: /(?i)\bfrom\s+(.+?)(?:\s+(?:in|to|on|via|using|for|at)\b.*|\s*[.!,(].*)?$/)?.1
                ?? line.firstMatch(of: /(?i)^(.+?)\s+(?:has\s+)?(?:sent|paid|transferred)\b/)?.1
            if let named, let name = Screen.name(after: "from", in: ["from \(named)"]) { return name }
        }
        return nil
    }
}
