import XCTest

/// Uses the app the way a person would. Each test starts on a phone where Kit is new.
/// Leaves pictures and a list of accessibility problems in build/walk.
@MainActor
final class FirstDayTest: XCTestCase {
    private let app = XCUIApplication()
    private let phone = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private let folder = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "build/walk")
    private var problems: [String] = []

    override func setUp() async throws {
        continueAfterFailure = false
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    /// Also leaves what was on the screen last, for when something went wrong.
    override func tearDown() async throws {
        try picture("last")
        try app.debugDescription.write(to: folder.appending(path: "last.txt"), atomically: true, encoding: .utf8)
        try phone.debugDescription.write(to: folder.appending(path: "last-phone.txt"), atomically: true, encoding: .utf8)
        try problems.joined(separator: "\n").write(to: folder.appending(path: "problems.txt"), atomically: true, encoding: .utf8)
    }

    /// Setup, a part, a payment, a restart, a new balance and a finished kit.
    func testFirstDay() throws {
        app.launchArguments = ["-AppleLocale", "en_IN"]
        app.launch()

        type("18375.50", in: "Money in your account")
        app.buttons["Next"].tap()
        type("15500", in: "Money for a month")
        app.buttons["Next"].tap()
        type("new headphones\n", in: "What do you want?")
        type("8000", in: "What does it cost?")
        try look("1-setup")
        app.buttons["Start this kit"].tap()

        let add = button("from today")
        XCTAssert(add.waitForExistence(timeout: 5))
        XCTAssert(button("₹18,375.50").exists)
        add.tap()
        XCTAssert(button("Saved at").waitForExistence(timeout: 5))
        try look("2-home")

        app.buttons["Add a payment by hand"].tap()
        type("80", in: "Amount")
        type("Corner Juice\n", in: "Name")
        app.buttons["Food"].tap()
        try look("3-payment")
        app.buttons["Save payment"].tap()
        XCTAssert(button("Corner Juice").waitForExistence(timeout: 5))
        XCTAssert(button("₹18,295.50").exists)

        // Nothing is lost when the app is closed.
        app.terminate()
        app.launch()
        XCTAssert(button("₹18,295.50").waitForExistence(timeout: 10))
        XCTAssert(button("Corner Juice").exists)

        button("In your account").tap()
        type("18795.50", in: "Balance")
        app.buttons["Save balance"].tap()
        let question = button("₹500 came in. Who sent it?")
        XCTAssert(question.waitForExistence(timeout: 5))
        app.swipeUp()
        try look("4-question")
        app.buttons["Friend"].tap()
        XCTAssert(question.waitForNonExistence(timeout: 5))

        app.buttons["Spending"].tap()
        XCTAssert(button("₹80").waitForExistence(timeout: 5))
        try look("5-spending")

        app.buttons["Kits"].tap()
        button("of ₹8,000").tap()
        type("7500", in: "Extra money")
        app.buttons["Add"].tap()
        let bought = app.buttons["I bought it"]
        XCTAssert(bought.waitForExistence(timeout: 5))
        try look("6-kits")
        bought.tap()
        app.buttons["Save payment"].tap()
        XCTAssert(app.staticTexts["What’s next?"].waitForExistence(timeout: 5))
        try look("7-bought")
        app.buttons["Home"].tap()
        XCTAssert(app.buttons["Start a kit"].waitForExistence(timeout: 5))
        XCTAssert(button("₹10,795.50").exists)
        XCTAssert(button("new headphones, From your kit").exists)
        try look("8-next")
    }

    /// A gaming kit, the questions about shortcuts, and the evening reminder with its answer.
    func testReminders() throws {
        app.launchArguments = ["-AppleLocale", "en_IN"]
        app.launch()
        type("20000", in: "Money in your account")
        app.buttons["Next"].tap()
        type("90000", in: "Money for a month")
        app.buttons["Next"].tap()
        type("Valorant skin\n", in: "What do you want?")
        type("18000", in: "What does it cost?")
        try look("1-goal")
        app.buttons["Start this kit"].tap()

        // One question at a time.
        let yes = app.buttons["Yes"], allow = phone.buttons["Allow"]
        XCTAssert(text("Want a nudge").waitForExistence(timeout: 5))
        try look("3-question")
        yes.tap()
        XCTAssert(allow.waitForExistence(timeout: 10))
        allow.tap()
        reach(app.buttons["Done"]).tap()
        XCTAssert(text("what you pay yet").waitForExistence(timeout: 5))
        yes.tap()
        // Never tapped here: it would have a shortcut signed each time.
        XCTAssert(app.buttons["Add to Shortcuts"].waitForExistence(timeout: 5))
        try look("4-guide")
        reach(app.buttons["I added it"]).tap()
        XCTAssert(text("money come in yet").waitForExistence(timeout: 5))
        yes.tap()
        reach(app.buttons["Make it by hand"]).tap()
        XCTAssert(app.buttons["Open a blank one"].waitForExistence(timeout: 5))
        try look("4-hand")
        reach(app.buttons["I added it"]).tap()
        XCTAssert(text("Should Kit ask").waitForExistence(timeout: 5))
        app.buttons["Later"].tap()
        XCTAssert(text("Should Kit ask").waitForNonExistence(timeout: 5))

        app.buttons["Settings"].tap()
        app.buttons["Reminders"].tap()
        XCTAssert(app.switches["Money left in the evening"].firstMatch.waitForExistence(timeout: 5) || app.switches.firstMatch.exists)
        try look("5-reminders")
        let time = DateFormatter()
        time.locale = Locale(identifier: "en_US_POSIX")
        time.dateFormat = "h mm a"
        let soon = time.string(from: .now.addingTimeInterval(150)).split(separator: " ").map(String.init)
        app.datePickers.firstMatch.buttons.firstMatch.tap()
        XCTAssert(app.pickerWheels.firstMatch.waitForExistence(timeout: 5))
        for (wheel, value) in zip(app.pickerWheels.allElementsBoundByIndex, [soon[0], soon[1], soon[2]]) { wheel.adjust(toPickerWheelValue: value) }
        try look("6-time")
        app.buttons["PopoverDismissRegion"].firstMatch.tap()
        reach(app.buttons["Done"]).tap()

        XCUIDevice.shared.press(.home)
        let reminder = phone.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'left today'")).firstMatch
        XCTAssert(reminder.waitForExistence(timeout: 200))
        try picture("7-evening")
        reminder.press(forDuration: 1.5)
        let put = phone.buttons["Put it in"]
        XCTAssert(put.waitForExistence(timeout: 10))
        try picture("8-answers")
        put.tap()
        let answer = phone.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'is in your Valorant skin kit'")).firstMatch
        XCTAssert(answer.waitForExistence(timeout: 20))
        try picture("9-answer")
        app.activate()
        app.buttons["Kits"].tap()
        XCTAssert(button("of ₹18,000").waitForExistence(timeout: 5))
        try look("10-kits")
    }

    private func text(_ words: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", words)).firstMatch
    }

    /// Scrolls down to something.
    private func reach(_ element: XCUIElement) -> XCUIElement {
        for _ in 0..<6 where !element.exists || !element.isHittable { app.swipeUp() }
        return element
    }

    private func button(_ words: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", words)).firstMatch
    }

    private func type(_ text: String, in field: String) {
        let field = app.textFields[field]
        XCTAssert(field.waitForExistence(timeout: 15))
        field.tap()
        // On a slow Mac, a tap gets lost while the last keyboard is still going away.
        if !app.keyboards.firstMatch.exists { field.tap() }
        field.typeText(text)
    }

    private func picture(_ name: String) throws {
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appending(path: "\(name).png"))
    }

    private func look(_ name: String) throws {
        // Lets what is moving come to rest.
        Thread.sleep(forTimeInterval: 1)
        try picture(name)
        try? app.performAccessibilityAudit { issue in
            let label = issue.element.map { $0.exists ? $0.label : "?" } ?? ""
            self.problems.append("\(name): \(issue.compactDescription) \(label)")
            return true
        }
    }
}
