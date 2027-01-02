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

/// Lines with a place on the screen: how far down, and how tall.
private func page(_ rows: (text: String, y: Double, height: Double)..., green: Bool = false) -> Screen? {
    Screen(rows.map { ScreenLine(text: $0.text, box: CGRect(x: 0, y: 1 - $0.y - $0.height, width: 0.4, height: $0.height), isGreen: green) })
}

/// Fave doesn't say what happened.
@Test func faveScreens() {
    func details(_ button: String, green: Bool) -> Screen? {
        page(("TRANSACTION DETAILS", 0.1, 0.02), ("₹1,250", 0.19, 0.03), ("Corner Juice", 0.2, 0.02), ("FOOD", 0.26, 0.01), (button, 0.26, 0.01),
             ("UPI REFERENCE NUMBER", 0.3, 0.01), ("700112345678", 0.33, 0.02), ("SPLIT WITH PEOPLE", 0.8, 0.02), green: green)
    }
    let payment = Screen.Payment(amount: 125_000, name: "Corner Juice", reference: "700112345678")
    #expect(details("EDIT", green: false) == .paid(payment))
    #expect(details("EDIT", green: true) == .received(payment))
    #expect(details("FAILED", green: false) == .notDone)
    // Right after paying, the amount is green as well.
    #expect(page(("₹80", 0.2, 0.05), ("Corner Juice", 0.28, 0.02), ("cornerjuice@upi", 0.31, 0.01), ("SPLIT DETAILS", 0.5, 0.02), green: true)
        == .paid(.init(amount: 8000, name: "Corner Juice")))
    // Nothing is paid yet.
    #expect(page(("PAYING", 0.1, 0.02), ("Corner Juice", 0.15, 0.02), ("cornerjuice@upi", 0.18, 0.01), ("₹80", 0.3, 0.05), ("SPLIT", 0.5, 0.02), ("PAY NOW", 0.9, 0.02)) == nil)
}

@Test(arguments: [
    ("21,250", "₹1,250", "₹1,250"),
    ("R 20.50", "₹20.50", "R ₹20.50"),
    ("799.00", "₹१9.००", "₹99.00"),
    ("You paid 280 to Illiyas Kirana", "You paid ₹80 to llliyas Kirana", "You paid ₹80 to Illiyas Kirana"),
    ("· 1,100", "₹1.100", "· ₹1,100"),
    ("71,100", "₹1100", "₹1,100"),
])
func bothReadingsMakeOneAmount(english: String, hindi: String, result: String) {
    #expect(ScreenLine.merged(english: [ScreenLine(text: english)], hindi: [ScreenLine(text: hindi)]) == [ScreenLine(text: result)])
}

@Test func anAmountOnlyOneReadingSawCountsWhenItIsClear() {
    #expect(ScreenLine.merged(english: [], hindi: [ScreenLine(text: "₹7")]) == [ScreenLine(text: "₹7")])
    #expect(ScreenLine.merged(english: [], hindi: [ScreenLine(text: "₹१")]) == [ScreenLine(text: "₹?")])
    #expect(Screen.amount(in: "₹1.250") == nil)
}

/// A wrong amount must never be saved, not even when a smaller one on the same screen is clear.
@Test(arguments: [("2180", "₹80"), ("R18,375.20", "₹18,37520"), ("21,250", "1,250"), ("1,250", "₹250"), ("20,50", "₹2050"), ("20.500", "₹20.500")])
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

/// Some apps leave the year out, and some payments are from before New Year.
@Test(arguments: [1, 20, 200], [true, false])
func theDateOnTheScreenIsUsed(daysAgo: Int, withYear: Bool) {
    let now = Date.now
    let then = now.addingTimeInterval(-86_400 * Double(daysAgo))
    let style = Date.FormatStyle(locale: Locale(identifier: "en_IN")).day().month(.abbreviated).hour().minute()
    let text = then.formatted(withYear ? style.year() : style)
    guard case .paid(let payment) = Screen([ScreenLine(text: "Paid to Corner Juice"), ScreenLine(text: "₹80"), ScreenLine(text: text)], now: now) else {
        Issue.record("not read as paid")
        return
    }
    #expect(abs((payment.date ?? now).timeIntervalSince(then)) < 61, "\(text)")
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
    ("Received ₹250 from Ravi Kumar\nDeposited in your State Bank Of India - 1234", 25_000, "Ravi Kumar"),
    ("Received ₹3,000\nRAVI KUMAR has sent ₹3,000 to your bank account SBI-1234", 300_000, "Ravi Kumar"),
    ("Bharat Interface for Money\nReceived INR 1.00 in your State Bank Of India account(XX1234) from RAVI KUMAR (ravi@ybl). For further details, check your BHIM app.", 100, "Ravi Kumar"),
    ("Ravi Kumar transferred Rs.90 to you", 9000, "Ravi Kumar"),
    ("You have received ₹1,000 from Ravi Kumar (UPI Ref: 700112345678)", 100_000, "Ravi Kumar"),
    ("Ravi Kumar paid you ₹250 for the electricity bill", 25_000, "Ravi Kumar"),
    ("Ravi Kumar paid you ₹250\nYour loan, as requested", 25_000, "Ravi Kumar"),
    ("Received ₹500", 50_000, nil),
    ("You’ve received ₹50.50", 5050, nil),
    ("₹2,500 sent to you", 250_000, nil),
    ("Refund of ₹499 has been credited to your account", 49_900, nil),
    ("Dear SBI UPI User, ur A/cX1234 credited by Rs500 on 02Jan27", 50_000, nil),
] as [(String, Int, String?)])
func moneyInNotifications(text: String, amount: Int, name: String?) {
    #expect(Screen.Payment(notification: text) == .init(amount: amount, name: name))
}

@Test(arguments: [
    "Get ₹100 cashback on your next recharge", "Ravi requested ₹500 from you", "You paid ₹80 to Corner Juice",
    "Your electricity bill of ₹900 is due", "You received a scratch card",
    "Instant loan\n₹50,000 credited to your bank account", "₹50,000 credited to your account in 5 minutes", "Get ₹50,000 credited to your account",
    "Want ₹50,000 credited to your account?", "₹5 lakh credited to your account", "₹500 will be credited to your account in 3 days",
    "Salary credited to your account? Start saving with ₹500", "Money received from Dad? Put ₹500 in gold", "You received ₹12,000 this month",
    "You have received a ₹200 gift card", "You've received ₹100 off on your next order", "Your friend sent you ₹51 cashback",
    "Ravi has sent you ₹500 collect request", "Ravi received ₹101 from PhonePe. Your turn", "Cashback\nYou received ₹21 from PhonePe",
    "We have received your payment of ₹299", "Payment of ₹299 received. Thank you", "Received ₹299 for your mobile number",
    "New bill received\n₹1,240 from City Power", "₹500 received by Ravi Kumar", "Your order of ₹499 is received",
    "2 new completed transaction updates\n· RAVI KUMAR has sent ₹3,000 to your bank account SBI-1234\n· ₹80 has been sent to Corner Juice",
])
func otherNotificationsAreIgnored(text: String) {
    #expect(Screen.Payment(notification: text) == nil)
}

@Test func receiptsSayWhatHappened() {
    var ledger = Ledger(balance: 1_000_000, checked: .distantPast, budget: 3_100_000, started: .distantPast)
    let screen = read("Paid to Corner Juice", "₹80", "700112345678")
    #expect(ledger.take(screen).message.hasPrefix("₹80 to Corner Juice is saved. You have "))
    #expect(ledger.take(screen).message == "You already saved ₹80 to Corner Juice, so it won’t count twice.")
    #expect(ledger.take(read("Paid to Xyz Traders", "₹80")).unsure?.name == "Xyz Traders")
    #expect(ledger.take(.balance(1_034_000)).message.hasPrefix("₹500 came in"))
    #expect(ledger.balance == 1_034_000)
}

/// Draws a payment screen and reads it back with the phone's own text reader.
@Test(.serialized, arguments: ["₹80", "₹1,250", "₹20.50", "₹7", "₹18,375.20", "₹2,000"])
func aDrawnScreenIsReadRight(amount: String) async throws {
    let image = draw([Word(text: amount, size: 130, y: 1100), Word(text: "Paid to Corner Juice", size: 52, y: 840),
                      Word(text: "UPI transaction ID", size: 34, y: 736), Word(text: "700112345678", size: 34, y: 668)])
    let lines = try await ScreenReader.lines(in: image)
    #expect(Screen(lines) == .paid(.init(amount: paise(amount)!, name: "Corner Juice", reference: "700112345678")), "\(lines)")
}

/// Fave's page with the details: a small rupee sign that the reader doesn't know, and a green arrow behind money that came in.
@Test(.serialized, arguments: ["7", "80", "1,250", "2,222", "20.50"], [false, true])
func aDrawnFavePageIsReadRight(digits: String, cameIn: Bool) async throws {
    let color = cameIn ? CGColor(red: 0.06, green: 0.56, blue: 0.53, alpha: 1) : CGColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1)
    let amount = Word(text: digits, size: 70, x: cameIn ? 974 : 1030, y: 840, share: 1, color: color, font: .emphasizedSystem)
    let image = draw([
        Word(text: "TRANSACTION DETAILS", size: 58, y: 1090), Word(text: "Corner Juice", size: 54, x: 134, y: 840, share: 0),
        amount,
        Word(text: "UPI REFERENCE NUMBER", size: 34, x: 134, y: 594, share: 0), Word(text: "700112345678", size: 44, x: 134, y: 502, share: 0),
        Word(text: "SPLIT WITH PEOPLE", size: 44, x: 218, y: 200, share: 0),
    ], arrow: cameIn, signBefore: amount)
    let payment = Screen.Payment(amount: paise(digits)!, name: "Corner Juice", reference: "700112345678")
    let lines = try await ScreenReader.lines(in: image)
    #expect(Screen(lines) == (cameIn ? .received(payment) : .paid(payment)), "\(lines)")
}

/// Right after paying, the amount is big, and the name stands close below it.
@Test func theNameBelowABigFaveAmountStays() async throws {
    let amount = Word(text: "1,250", size: 140, x: 620, y: 1000, color: CGColor(red: 0.06, green: 0.56, blue: 0.53, alpha: 1), font: .emphasizedSystem)
    let image = draw([
        amount, Word(text: "Corner Juice", size: 54, y: 902), Word(text: "cornerjuice@upi", size: 40, y: 800),
        Word(text: "SPLIT DETAILS", size: 44, x: 134, y: 400, share: 0),
    ], signBefore: amount)
    let lines = try await ScreenReader.lines(in: image)
    #expect(Screen(lines) == .paid(.init(amount: 125_000, name: "Corner Juice")), "\(lines)")
}

/// It starts at x with a share of 0, ends there with 1, and has x in its middle with a half.
private struct Word {
    var text: String
    var size: Double
    var x = 585.0
    var y: Double
    var share = 0.5
    var color = CGColor(red: 0, green: 0, blue: 0, alpha: 1)
    var font = CTFontUIFontType.system

    var line: CTLine {
        CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateUIFontForLanguage(font, size, nil)!,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
        ]))
    }
    var width: Double { CTLineGetTypographicBounds(line, nil, nil, nil) }
}

/// The rupee sign of Fave's font, and how dark each of its pixels is.
private let faveSign = """
1899999999999999997
1788889999999999886
.......399999996...
........499999981..
........189999993..
1899999999999999997
1788888889999999986
........299999994..
........699999993..
......15999999992..
18999999999999971..
1899999999999994...
1899999999999971...
189999999999992....
18999999999993.....
1899999999982......
18999999973........
.79999995..........
.399999992.........
..79999996.........
..399999992........
...699999971.......
...299999994.......
....699999981......
....299999995......
.....699999982.....
.....299999996.....
......699999992....
......299999997....
.......699999993...
.......2999999971..
........699999994..
""".split(separator: "\n")

private func draw(_ words: [Word], arrow: Bool = false, signBefore amount: Word? = nil) -> Data {
    let context = CGContext(data: nil, width: 1170, height: 1400, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 1170, height: 1400))
    for word in words {
        context.textPosition = CGPoint(x: word.x - word.width * word.share, y: word.y)
        CTLineDraw(word.line, context)
    }
    if let amount {
        let scale = amount.size / 70, left = (amount.x - amount.width * amount.share - 20 * scale).rounded()
        for (row, pixels) in faveSign.enumerated() {
            for (column, pixel) in pixels.enumerated() {
                context.setFillColor(amount.color.copy(alpha: Double(String(pixel)).map { $0 / 9 } ?? 0)!)
                context.fill(CGRect(x: left + Double(column) * scale, y: amount.y + Double(faveSign.count - 1 - row) * scale, width: scale, height: scale))
            }
        }
    }
    if arrow {
        context.setFillColor(CGColor(red: 0.41, green: 0.88, blue: 0.75, alpha: 1))
        context.fillEllipse(in: CGRect(x: 986, y: 834, width: 56, height: 56))
        context.setStrokeColor(CGColor(red: 0.06, green: 0.56, blue: 0.53, alpha: 1))
        context.setLineWidth(6)
        context.addLines(between: [CGPoint(x: 1002, y: 874), CGPoint(x: 1002, y: 850), CGPoint(x: 1026, y: 850)])
        context.move(to: CGPoint(x: 1002, y: 850))
        context.addLine(to: CGPoint(x: 1026, y: 874))
        context.strokePath()
    }
    let data = NSMutableData()
    let file = CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(file, context.makeImage()!, nil)
    CGImageDestinationFinalize(file)
    return data as Data
}
