import Foundation
import Testing
@testable import KitCore

private let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    return calendar
}()

/// A time in January 2027.
private func january(_ day: Int, _ hour: Int = 12, _ minute: Int = 0) -> Date {
    calendar.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
}

@Test func moneyIsShownTheIndianWay() {
    #expect(rupees(12_345_600) == "₹1,23,456")
    #expect(rupees(8050) == "₹80.50")
    #expect(rupees(-8000) == "-₹80")
    #expect(paise("1,200.50") == 120_050)
    #expect(paise("₹80") == 8000)
    #expect(paise("") == nil)
    #expect(paise("0") == nil)
    #expect(balance("0") == 0)
    #expect([8000, 8050].map(typed).map(paise) == [8000, 8050])
}

@Test func partsArePaidForOneByOne() {
    let progress = KitProgress(saved: 460_000, price: 800_000)
    #expect(progress.parts == 5)
    #expect(progress.need == 20_000)
    #expect(progress.nextPart == 0.75)

    for price in [799_900, 100, 1_000, 123_456, 30_000_000] {
        var saved = 0, steps = 0
        while saved < price {
            saved += KitProgress(saved: saved, price: price).need
            steps += 1
            #expect(steps <= 10)
        }
        #expect(saved == price)
        #expect(KitProgress(saved: saved, price: price).parts == 10)
    }
}

@Test func theBalanceFollowsTheMoney() {
    var ledger = Ledger(balance: 100_000, checked: january(1))
    let lunch = ledger.add(Entry(kind: .paid, amount: 8000, date: january(2), name: "Corner Juice"))
    #expect(ledger.balance == 92_000)
    #expect(ledger.add(Entry(kind: .paid, amount: 8000, date: january(2, 12, 5), name: "corner juice")) == nil)
    ledger.add(Entry(kind: .received, amount: 50_000, date: january(3)))
    ledger.add(Entry(kind: .saved, amount: 20_000, date: january(3)))
    #expect(ledger.balance == 142_000)

    var fixed = lunch!
    fixed.amount = 9000
    ledger.update(fixed)
    #expect(ledger.balance == 141_000)
    ledger.remove(fixed.id)
    #expect(ledger.balance == 150_000)
}

@Test func aTypedAmountIsNotCountedTwice() {
    var ledger = Ledger(balance: 100_000)
    ledger.add(Entry(kind: .paid, amount: 8000, date: january(2, 12, 2)))
    let kept = ledger.add(Entry(kind: .paid, amount: 8000, date: january(2), name: "Corner Juice", purpose: .food, reference: "700112345678"))
    #expect(ledger.entries.count == 1)
    #expect(kept?.name == "Corner Juice" && kept?.purpose == .food)
    #expect(ledger.balance == 92_000)
}

@Test func aBalanceCheckFindsMissedMoney() {
    var ledger = Ledger(balance: 100_000)
    #expect(ledger.check(90_000, at: january(1)) == 0)
    #expect(ledger.entries.isEmpty)

    #expect(ledger.check(132_000, at: january(5)) == 42_000)
    #expect(ledger.entries.map(\.kind) == [.received])

    // An ₹80 payment remembered later was part of that gap, so ₹500 must have come in.
    ledger.add(Entry(kind: .paid, amount: 8000, date: january(4), name: "Corner Juice"))
    #expect(ledger.balance == 132_000)
    #expect(ledger.entries.first { $0.gap }?.amount == 50_000)

    ledger.add(Entry(kind: .received, amount: 50_000, date: january(3), name: "Ravi"))
    #expect(!ledger.entries.contains { $0.gap })
    #expect(ledger.balance == 132_000)
}

@Test func anOlderPaymentGoesUnderItsOwnDay() {
    var ledger = Ledger(balance: 1_000_000, checked: january(2), budget: 3_100_000, started: january(2))
    ledger.check(1_050_000, at: january(3))
    let left = ledger.leftToday(now: january(5))

    // From before setup: it was in the first balance, and that month's money is gone.
    for (day, amount) in [(-13, 24_000), (1, 9000)] {
        let old = ledger.take(.paid(.init(amount: amount, name: "Corner Juice", date: january(day))), now: january(5))
        #expect(old.message.contains(" to Corner Juice is saved under ") && old.message.hasSuffix(". What’s left for today stays the same."))
    }
    #expect(ledger.leftToday(now: january(5)) == left)
    #expect(ledger.balance == 1_050_000 && ledger.entries.first { $0.gap }?.amount == 50_000)

    // From earlier this month: today's share gets a little smaller.
    #expect(ledger.take(.paid(.init(amount: 270_000, name: "Books", date: january(4))), now: january(5)).message.hasSuffix(ledger.leftLine(now: january(5))))
    #expect(ledger.leftToday(now: january(5)) == left - 10_000)

    #expect(ledger.take(.paid(.init(amount: 8000, name: "Corner Juice")), now: january(5)).message == "₹80 to Corner Juice is saved. \(ledger.leftLine(now: january(5)))")
    #expect(ledger.leftToday(now: january(5)) == left - 18_000)
    #expect(ledger.balance == 1_050_000 - 278_000)

    // Home shows them all on the day they were saved, and nowhere but under their own day after that.
    #expect(ledger.today(now: january(5)).count == 4)
    #expect(ledger.today(now: january(6)).isEmpty)
    #expect(ledger.take(.received(.init(amount: 50_000, name: "Ravi", date: january(4))), now: january(5)).message.hasPrefix("₹500 from Ravi came in on "))
}

/// The setup once divided every month by 30, and said more than Home.
@Test func setupAndHomeAgreeOnADay() {
    #expect(Ledger.dayLine(for: 600_000, now: january(2), calendar: calendar) == "That’s ₹193 a day. January has 31 days.")
    #expect(Ledger(budget: 600_000, started: january(2)).leftToday(now: january(2), calendar: calendar) == 19_300)
}

@Test func everyDayGetsItsShare() {
    var ledger = Ledger(budget: 3_100_000, started: january(1).addingTimeInterval(-90 * 86_400))
    #expect(ledger.leftToday(now: january(1), calendar: calendar) == 100_000)

    ledger.add(Entry(kind: .paid, amount: 1_000_000, date: january(5)))
    ledger.add(Entry(kind: .saved, amount: 100_000, date: january(6)))
    ledger.add(Entry(kind: .saved, amount: 500_000, date: january(6), extra: true))
    // ₹20,000 left on the 12th, with 20 days to go.
    #expect(ledger.leftToday(now: january(12), calendar: calendar) == 100_000)
    ledger.add(Entry(kind: .paid, amount: 103_000, date: january(12, 9)))
    #expect(ledger.leftToday(now: january(12), calendar: calendar) == -3000)
    #expect(ledger.leftLine(now: january(12), calendar: calendar) == "You are ₹30 over for today.")

    // Starting halfway through a month only uses the days that are left.
    let late = Ledger(budget: 3_100_000, started: january(22))
    #expect(late.leftToday(now: january(22), calendar: calendar) == 100_000)
}

@Test func buyingTheThingYouSavedForIsNotSpending() {
    let goal = Goal(name: "Headphones", kit: "headphones", price: 800_000)
    var ledger = Ledger(budget: 3_100_000, started: january(1), goals: [goal])
    ledger.add(Entry(kind: .paid, amount: 800_000, date: january(1), name: "Amazon", goal: goal.id))
    #expect(ledger.leftToday(now: january(1), calendar: calendar) == 100_000)
    #expect(ledger.spending(now: january(1), calendar: calendar).isEmpty)
}

@Test func spendingIsAddedUp() {
    var ledger = Ledger()
    for (day, name, amount) in [(1, "Canteen", 11_000), (2, "Canteen", 11_000), (3, "canteen", 12_000), (3, "Metro", 4500)] {
        ledger.add(Entry(kind: .paid, amount: amount, date: january(day, 13, 24), name: name, purpose: ledger.purpose(for: name)))
    }
    let spending = ledger.spending(now: january(10), calendar: calendar)
    #expect(spending.map(\.purpose) == [.food, .travel])
    #expect(spending[0].shops == [.init(name: "canteen", times: 3, total: 34_000)])
    #expect(ledger.tip(now: january(4), calendar: calendar) == Tip(shop: "canteen", skip: 1, keeps: 11_000, remindAt: 750))

    #expect(Spending.block(part: 80_000, biggest: 248_000) == 80_000)
    #expect(Spending.block(part: 3_000_000, biggest: 248_000) == 50_000)
    #expect(Spending.block(part: 5000, biggest: 248_000) == 50_000)
    #expect(Spending.block(part: nil, biggest: 100) == 1000)
}

@Test func aKitIsDoneOnceItsThingIsBought() {
    let phone = Goal(name: "Phone", kit: "phone", price: 800_000), trip = Goal(name: "Trip", kit: "beach", price: 500_000)
    var ledger = Ledger(balance: 2_000_000, checked: january(1), budget: 1_000_000, started: january(1), goals: [phone, trip])
    ledger.add(Entry(kind: .saved, amount: 800_000, date: january(2), goal: phone.id))
    #expect(ledger.currentGoal == phone)

    // Cheap things and things nobody saved for aren't the phone.
    #expect(ledger.goals(for: Entry(kind: .paid, amount: 20_000, date: january(3))).isEmpty)
    #expect(ledger.goals(for: Entry(kind: .paid, amount: 900_000, date: january(3))).isEmpty)
    var payment = Entry(kind: .paid, amount: 750_000, date: january(3), name: "Phone Shop")
    #expect(ledger.goals(for: payment) == [phone])
    payment.goal = phone.id
    ledger.add(payment)
    #expect(ledger.currentGoal == trip)
    #expect(ledger.goals(for: payment) == [phone])

    ledger.remove(payment.id)
    ledger.showFirst(trip)
    #expect(ledger.goals == [trip, phone])
    ledger.remove(phone)
    #expect(ledger.goals == [trip] && ledger.entries.isEmpty)
}

@Test func unknownMoneyIsAskedAbout() {
    var ledger = Ledger()
    ledger.entries = [
        Entry(kind: .received, amount: 50_000, date: january(1)),
        Entry(kind: .received, amount: 50_000, date: january(13)),
        Entry(kind: .paid, amount: 8000, date: january(14, 9)),
        Entry(kind: .paid, amount: 9000, date: january(14, 10), name: "Cafe", purpose: .food),
    ]
    #expect(ledger.questions(now: january(14)).map(\.amount) == [8000, 50_000])
    #expect(ledger.days(calendar: calendar).map(\.entries.count) == [2, 1, 1])
}

@Test func theEveningReminderSaysWhatIsLeft() {
    var ledger = Ledger(budget: 3_100_000, started: january(1).addingTimeInterval(-90 * 86_400))
    #expect(ledger.leftovers(from: january(5), calendar: calendar).isEmpty)
    ledger.nudges = Nudges()
    ledger.goals = [Goal(name: "Headphones", kit: "headphones", price: 800_000)]
    ledger.add(Entry(kind: .paid, amount: 40_000, date: january(5)))

    let evenings = ledger.leftovers(from: january(5), calendar: calendar)
    #expect(evenings.map(\.evening) == (5...11).map { january($0, 21, 30) })
    // Every evening gives what the screens would show then.
    #expect(evenings.map(\.amount) == (5...11).map { ledger.leftToday(now: january($0, 21, 30), calendar: calendar) })
    // Too late for today, and nothing to say on a day that is already spent.
    #expect(ledger.leftovers(from: january(5, 21, 31), calendar: calendar).first?.evening == january(6, 21, 30))
    ledger.add(Entry(kind: .paid, amount: 300_000, date: january(5, 13)))
    #expect(ledger.leftovers(from: january(5), calendar: calendar).first?.evening == january(6, 21, 30))
    ledger.nudges?.leftover = nil
    #expect(ledger.leftovers(from: january(5), calendar: calendar).isEmpty)
}

@Test func leftoversGoIntoTheKit() {
    var ledger = Ledger(budget: 3_100_000, started: january(1).addingTimeInterval(-90 * 86_400))
    let goal = Goal(name: "Headphones", kit: "headphones", price: 50_000)
    ledger.goals = [goal]
    ledger.nudges = Nudges()
    let evening = january(1, 21, 30)
    #expect(ledger.leftovers(from: january(1), calendar: calendar).first == Leftover(evening: evening, amount: 100_000, fits: 50_000))

    // Answered the next day: what else was paid that evening counts, and what was paid since doesn't.
    ledger.add(Entry(kind: .paid, amount: 90_000, date: january(1, 22)))
    ledger.add(Entry(kind: .paid, amount: 20_000, date: january(2, 9)))
    #expect(ledger.saveLeftover(50_000, from: evening, into: goal, calendar: calendar) == 10_000)
    #expect(ledger.leftToday(now: january(1, 23), calendar: calendar) == 0)
    #expect(ledger.leftToday(now: january(2), calendar: calendar) == 80_000)
    #expect(ledger.saveLeftover(50_000, from: evening, into: goal, calendar: calendar) == nil)

    // Another kit went to Home since. The money still goes into the one the reminder named.
    ledger.showFirst(Goal(name: "Mouse", kit: "mouse", price: 50_000))
    #expect(ledger.saveLeftover(50_000, from: january(2), into: goal, calendar: calendar) == 40_000)
    #expect(ledger.progress(goal).isDone && !ledger.needsMoney(goal))
    #expect(ledger.goalToFill?.name == "Mouse")
    #expect(ledger.saveLeftover(50_000, from: january(3), into: goal, calendar: calendar) == nil)
}

@Test(arguments: [
    ("80", 8000, nil, nil), ("80 chai", 8000, "Chai", Purpose.food), ("₹1,200.50 for shoes", 120_050, "Shoes", nil),
    ("auto 45", 4500, "Auto", .travel), ("rs 60 to Raju Tea", 6000, "Raju Tea", .food),
] as [(String, Int, String?, Purpose?)])
func anAnswerBecomesAPayment(answer: String, amount: Int, name: String?, purpose: Purpose?) {
    var ledger = Ledger(balance: 1_000_000)
    for unclear in ["nothing", "2 samosas 40"] { _ = ledger.take(answer: unclear, at: january(2)) }
    #expect(ledger.entries.isEmpty)
    _ = ledger.take(answer: answer, at: january(2))
    let entry = ledger.entries.first
    #expect(entry?.amount == amount && entry?.name == name && entry?.purpose == purpose)
    #expect(ledger.balance == 1_000_000 - amount)
}

@Test func aLateAnswerIsNotCountedTwice() {
    var ledger = Ledger(balance: 100_000)
    ledger.add(Entry(kind: .paid, amount: 8000, date: january(2), name: "Raju"))
    #expect(ledger.take(answer: "80 chai", at: january(2, 12, 20)).message == "You already saved ₹80 to Raju. If this was another one, tap to add it.")
    #expect(ledger.balance == 92_000)
    _ = ledger.take(answer: "80 chai", at: january(2, 14))
    #expect(ledger.balance == 84_000)
}

@Test func setupAsksOneThingAtATime() {
    var ledger = Ledger()
    #expect(ledger.nextStep(after: nil) == .reminders)
    // Put off, so the others get their turn first.
    #expect(ledger.nextStep(after: .reminders) == .paid)
    #expect(ledger.nextStep(after: .forgot) == .reminders)
    ledger.nudges = Nudges()
    ledger.made = ["paid", "received"]
    #expect([nil, .paid, .forgot].map { ledger.nextStep(after: $0) } == [.forgot, .forgot, .forgot])
    ledger.made?.insert("forgot")
    #expect(ledger.nextStep(after: nil) == nil)
}

@Test func daysInARowAreCounted() {
    var ledger = Ledger()
    ledger.entries = [1, 3, 4, 4, 5].map { Entry(kind: .saved, amount: 1000, date: january($0)) } + [Entry(kind: .paid, amount: 1000, date: january(6))]
    #expect([2, 5, 6, 7].map { ledger.streak(before: january($0), calendar: calendar) } == [1, 2, 3, 0])
}

@Test func aPriceIsWeighed() {
    var ledger = Ledger(budget: 1_500_000)
    #expect(ledger.weigh(150_000) == "That’s three days of your money.")
    ledger.goals = [Goal(name: "Headphones", kit: "headphones", price: 800_000)]
    #expect(ledger.weigh(20_000) == "That’s less than a day of your money.")
    #expect(ledger.weigh(90_000) == "That’s one day of your money, or one part of your Headphones kit.")
    #expect(ledger.weigh(1_000_000) == "That’s 20 days of your money, or 12 parts of your Headphones kit.")
}

@Test func aFileFromTheFirstVersionStillOpens() throws {
    let file = #"{"balance":100,"budget":200,"entries":[],"goals":[],"started":0,"usedDoubleTap":true}"#
    let ledger = try JSONDecoder().decode(Ledger.self, from: Data(file.utf8))
    #expect(ledger.balance == 100 && ledger.usedDoubleTap && ledger.nudges == nil)
}
