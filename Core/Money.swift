import Foundation

/// Money is kept as whole paise. Gives "₹1,23,456", or "₹80.50" when there are paise.
func rupees(_ paise: Int) -> String {
    let places = paise.isMultiple(of: 100) ? 0 : 2
    return (Decimal(paise) / 100).formatted(
        .currency(code: "INR").locale(Locale(identifier: "en_IN")).precision(.fractionLength(places))
    )
}

/// The same amount as someone would type it: "1200" or "80.5".
func typed(_ paise: Int) -> String {
    paise.isMultiple(of: 100) ? "\(paise / 100)" : "\(Decimal(paise) / 100)"
}

/// Reads "1,200.50" or "₹80" as paise. Nil when there is no sensible amount in it.
func paise(_ text: String) -> Int? {
    let digits = text.filter { ("0"..."9").contains($0) || $0 == "." }
    guard let value = Decimal(string: digits), value > 0, value < 1_000_000_000 else { return nil }
    return NSDecimalNumber(decimal: value * 100).intValue
}

/// An account can be empty, a payment can't.
func balance(_ text: String) -> Int? {
    text == "0" ? 0 : paise(text)
}

/// "three" for 3. Falls back to digits above ten.
func inWords(_ number: Int) -> String {
    let words = ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"]
    return words.indices.contains(number) ? words[number] : number.formatted()
}
