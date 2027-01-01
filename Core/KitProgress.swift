/// How far along a kit is.
struct KitProgress: Equatable, Sendable {
    let saved: Int
    let price: Int

    var isDone: Bool { saved >= price }

    /// Parts that are paid for, 0 to 10.
    var parts: Int { min(10, saved * 10 / price) }

    /// How much of the next part is paid for, 0 to 1.
    var nextPart: Double { isDone ? 0 : Double(saved * 10 % price) / Double(price) }

    /// What the next part still costs, in whole rupees.
    var need: Int {
        let mark = (price * (parts + 1) + 9) / 10
        return max(0, min((mark - saved + 99) / 100 * 100, price - saved))
    }
}
