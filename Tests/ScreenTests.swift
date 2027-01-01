import CoreGraphics
import CoreText
import Foundation
import ImageIO
import Testing
@testable import KitCore

private func read(_ lines: String...) -> Screen? { Screen(lines.map { ScreenLine(text: $0) }) }

@Test func paidScreens() {
    #expect(read("To Corner Juice", "+91 98765 43210", "₹80", "Completed", "UPI transaction ID", "700112345678", "From: Asha Rao (State Bank of India)")
        == .paid(.init(amount: 8000, name: "Corner Juice", reference: "700112345678")))
    #expect(read("Transaction Successful", "Paid to", "₹1,250", "CITY STATIONERS", "citystationers@ybl", "Debited from", "XXXXXX1234", "₹1,250", "UTR: 700198765432")
        == .paid(.init(amount: 125_000, name: "City Stationers", reference: "700198765432")))
    #expect(read("Paid Successfully", "₹20.50", "Rupees Twenty and Fifty Paise Only", "to Raju Tea Stall")
        == .paid(.init(amount: 2050, name: "Raju Tea Stall")))
    #expect(read("₹80 paid to Cafe at the Corner on 1 Jan 2020") == .paid(.init(amount: 8000, name: "Cafe at the Corner")))
}

@Test func otherScreens() {
    #expect(read("Received from", "Ravi Kumar", "₹500", "Transaction Successful") == .received(.init(amount: 50_000, name: "Ravi Kumar")))
    #expect(read("From Ravi Kumar", "₹500", "Completed", "To: Asha Rao") == .received(.init(amount: 50_000, name: "Ravi Kumar")))
    #expect(read("State Bank of India", "Available balance", "₹18,375.20") == .balance(1_837_520))
    #expect(read("Payment failed", "₹80", "To Corner Juice") == .notDone)
    #expect(read("Scan any QR code", "Pay bills", "Win up to ₹500") == nil)
    #expect(read("Today", "From Ravi Kumar", "₹500", "Completed", "To: Asha Rao") == .received(.init(amount: 50_000, name: "Ravi Kumar")))
    #expect(read("Check bank balance", "Invite a friend and get ₹201") == nil)
    #expect(read("Bank balance fetched", "successfully", "₹18,375.20") == .balance(1_837_520))
    #expect(read("Transaction Successful", "₹80", "Available balance: ₹18,295.20") == .paid(.init(amount: 8000)))
}

@Test(arguments: [
    ("21,250", "₹1,250", "₹1,250"),
    ("R 20.50", "₹20.50", "R ₹20.50"),
    ("799.00", "₹१9.००", "₹99.00"),
    ("You paid 280 to Illiyas Kirana", "You paid ₹80 to llliyas Kirana", "You paid ₹80 to Illiyas Kirana"),
])
func bothReadingsMakeOneAmount(english: String, hindi: String, result: String) {
    #expect(ScreenLine.merged(english: [ScreenLine(text: english)], hindi: [ScreenLine(text: hindi)]) == [ScreenLine(text: result)])
}

@Test func anAmountOnlyOneReadingSawCountsWhenItIsClear() {
    #expect(ScreenLine.merged(english: [], hindi: [ScreenLine(text: "₹7")]) == [ScreenLine(text: "₹7")])
    #expect(ScreenLine.merged(english: [], hindi: [ScreenLine(text: "₹१")]) == [ScreenLine(text: "₹?")])
}

/// A wrong amount must never be saved, not even when a smaller one on the same screen is clear.
@Test(arguments: [("2180", "₹80"), ("R18,375.20", "₹18,37520"), ("21,250", "1,250")])
func anAmountInDoubtIsAskedFor(english: String, hindi: String) {
    let words = ["Paid to Corner Juice", "700112345678", "₹5 cashback"].map { ScreenLine(text: $0, box: CGRect(x: 0, y: 0, width: 1, height: 0.02)) }
    let box = CGRect(x: 0, y: 0.5, width: 1, height: 0.1)
    let lines = ScreenLine.merged(english: [ScreenLine(text: english, box: box)], hindi: [ScreenLine(text: hindi, box: box)])
    #expect(Screen(lines + words) == .noAmount)
    #expect(Screen(lines + words, amount: 125_000) == .paid(.init(amount: 125_000, name: "Corner Juice", reference: "700112345678")))
}

@Test func advertsAreNotThePayment() {
    func line(_ text: String, _ height: Double) -> ScreenLine { ScreenLine(text: text, box: CGRect(x: 0, y: 0, width: 1, height: height)) }
    let payment = [line("You won ₹5 cashback", 0.06), line("₹80", 0.05), line("Paid to Corner Juice", 0.02)]
    #expect(Screen(payment + [line("Flat ₹500 OFF", 0.08)]) == .paid(.init(amount: 8000, name: "Corner Juice")))
    #expect(Screen(payment + [line("Loans from ₹50,000", 0.08)]) == .noAmount)
}

@Test func aBalanceInDoubtIsAskedForToo() {
    let lines = ["State Bank of India XXXX1234", "Available balance", "R1"].map { ScreenLine(text: $0) }
    #expect(Screen(lines) == .noAmount)
    #expect(Screen(lines, amount: 100) == .balance(100))
}

@Test func theDateOnTheScreenIsUsed() {
    let now = Date.now
    let yesterday = now.addingTimeInterval(-86_400)
    let text = yesterday.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: Locale(identifier: "en_IN")))
    guard case .paid(let payment) = Screen([ScreenLine(text: "Paid to Corner Juice"), ScreenLine(text: "₹80"), ScreenLine(text: text)], now: now) else {
        Issue.record("not read as paid")
        return
    }
    #expect(abs((payment.date ?? now).timeIntervalSince(yesterday)) < 61)
}

@Test func aDateWithoutATimeIsNotTakenForNoon() throws {
    let evening = try #require(Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: .now))
    let text = evening.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: Locale(identifier: "en_IN")))
    let lines = ["Paid to Corner Juice", "₹80", text].map { ScreenLine(text: $0) }
    #expect(Screen(lines, now: evening) == .paid(.init(amount: 8000, name: "Corner Juice")))
}

@Test(arguments: [
    ("Ravi Kumar sent you ₹500.00", 50_000, "Ravi Kumar"),
    ("₹1,500 received from Ravi Kumar", 150_000, "Ravi Kumar"),
    ("Payment received\nRs. 20 from RAVI KUMAR in your bank account", 2000, "Ravi Kumar"),
    ("You received ₹500 from Ravi. Tap to view.", 50_000, "Ravi"),
])
func moneyInNotifications(text: String, amount: Int, name: String) {
    #expect(Screen.Payment(notification: text) == .init(amount: amount, name: name))
}

@Test(arguments: [
    "Get ₹100 cashback on your next recharge", "Ravi requested ₹500 from you", "You paid ₹80 to Corner Juice",
    "Your electricity bill of ₹900 is due", "You received a scratch card",
])
func otherNotificationsAreIgnored(text: String) {
    #expect(Screen.Payment(notification: text) == nil)
}

@Test func receiptsSayWhatHappened() {
    var ledger = Ledger(balance: 1_000_000, checked: .distantPast, budget: 3_100_000, started: .distantPast)
    let screen = read("Paid to Corner Juice", "₹80", "700112345678")
    #expect(ledger.take(screen).message.hasPrefix("₹80 to Corner Juice. "))
    #expect(ledger.take(screen).message == "You already saved ₹80 to Corner Juice, so it won’t count twice.")
    #expect(ledger.take(read("Paid to Xyz Traders", "₹80")).unsure?.name == "Xyz Traders")
    #expect(ledger.take(.balance(1_034_000)).message.hasPrefix("₹500 came in"))
    #expect(ledger.balance == 1_034_000)
}

/// Draws a payment screen and reads it back with the phone's own text reader.
@Test(.serialized, arguments: ["₹80", "₹1,250", "₹20.50", "₹7", "₹18,375.20", "₹2,000"])
func aDrawnScreenIsReadRight(amount: String) async throws {
    let image = draw([(amount, 130), ("Paid to Corner Juice", 52), ("UPI transaction ID", 34), ("700112345678", 34)])
    let lines = try await ScreenReader.lines(in: image)
    #expect(Screen(lines) == .paid(.init(amount: paise(amount)!, name: "Corner Juice", reference: "700112345678")), "\(lines)")
}

private func draw(_ rows: [(text: String, size: Double)]) -> Data {
    let context = CGContext(data: nil, width: 1170, height: 1400, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 1170, height: 1400))
    var y = 1100.0
    for row in rows {
        let font = CTFontCreateUIFontForLanguage(.system, row.size, nil)!
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: row.text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]))
        context.textPosition = CGPoint(x: (1170 - CTLineGetTypographicBounds(line, nil, nil, nil)) / 2, y: y)
        CTLineDraw(line, context)
        y -= row.size * 2
    }
    let data = NSMutableData()
    let file = CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(file, context.makeImage()!, nil)
    CGImageDestinationFinalize(file)
    return data as Data
}
