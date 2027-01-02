/// Which reminders someone wants.
struct Nudges: Codable, Equatable, Sendable {
    /// Minutes after midnight for what is left of the day's money. Nil when it is off.
    var leftover: Int? = 21 * 60 + 30
    /// "Did you just pay?" when a UPI app closes.
    var afterClosing = true
    /// Money that came in by itself.
    var moneyIn = true
}
