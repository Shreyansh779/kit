#if DEBUG
import Foundation

/// Made-up money for pictures of the app, switched on with "-demo". Nothing in it is saved.
enum Demo {
    static let isOn = ProcessInfo.processInfo.arguments.contains("-demo")
    /// "-open pay" and so on, to take a picture of one screen.
    static let screen = UserDefaults.standard.string(forKey: "open")
    /// Thursday 14 January 2027, 2 pm.
    static let now = date(14, 14, 0)

    static var ledger: Ledger? {
        guard isOn else { return nil }
        guard screen != "setup" else { return Ledger() }
        let headphones = Goal(name: "Headphones", kit: "headphones", price: 8000_00)
        let trip = Goal(name: "Goa trip", kit: "beach", price: 15_000_00)
        let emergency = Goal(name: "Emergency money", kit: "piggy bank", price: 10_000_00)
        var ledger = Ledger(balance: 18_375_00, checked: date(14, 13, 40), budget: 17_000_00, started: date(1, 9, 0, month: 12, year: 2026))
        ledger.goals = [headphones, trip, emergency]
        if screen != "question" {
            ledger.made = Set(Shortcut.allCases.map(\.rawValue))
            ledger.nudges = Nudges()
        }
        ledger.entries = [
            saved(3615, headphones, date(20, 18, 0, month: 12, year: 2026)), saved(985, headphones, date(9, 19, 0)),
            saved(2500, trip, date(24, 18, 0, month: 12, year: 2026)), saved(500, trip, date(10, 19, 0)),
            saved(1000, emergency, date(28, 18, 0, month: 12, year: 2026)),
            paid(400, "Pizza Corner", .food, date(9, 21, 0)), paid(250, "Fresh Juice", .food, date(7, 17, 0)), paid(200, "Star Bakery", .food, date(5, 18, 0)),
            paid(990, "FreshCart", .shopping, date(8, 20, 0)), paid(400, "City Stationers", .shopping, date(6, 12, 0)),
            paid(340, "Autos", .travel, date(11, 22, 0)), paid(500, "Movies", .fun, date(9, 18, 0)), paid(220, "Games", .fun, date(3, 16, 0)),
            paid(500, "Phone recharge", .bills, date(2, 10, 0)),
            Entry(kind: .received, amount: 500_00, date: date(14, 11, 30)),
        ]
        ledger.entries += (4...14).map { paid(110, "Campus Canteen", .food, date($0, 13, 24)) }
        if screen == "question" {
            ledger.entries.append(Entry(kind: .paid, amount: 240_00, date: date(18, 19, 30, month: 12, year: 2026), name: "Pizza Corner", purpose: .food, added: now))
        }
        // Once a day, and some days twice.
        ledger.entries += (0..<21).map { paid(20, "Raju Tea Stall", .food, date($0 < 14 ? 14 - $0 : 27 - $0, $0 < 14 ? 8 : 16, 40)) }
        ledger.entries += (0..<18).map { paid(45, "Metro", .travel, date($0 < 14 ? 14 - $0 : 27 - $0, $0 < 14 ? 9 : 19, 5)) }
        return ledger
    }

    /// Three UPI apps that a simulator doesn't have.
    static var apps: [UPIApp]? { isOn ? Array(UPIApp.all.prefix(3)) : nil }

    private static func paid(_ rupees: Int, _ shop: String, _ purpose: Purpose, _ date: Date) -> Entry {
        Entry(kind: .paid, amount: rupees * 100, date: date, name: shop, purpose: purpose)
    }

    private static func saved(_ rupees: Int, _ goal: Goal, _ date: Date) -> Entry {
        Entry(kind: .saved, amount: rupees * 100, date: date, goal: goal.id)
    }

    private static func date(_ day: Int, _ hour: Int, _ minute: Int, month: Int = 1, year: Int = 2027) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) ?? .now
    }
}
#endif
