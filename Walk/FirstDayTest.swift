import XCTest

/// Uses the app the way a person would on the first day: setup, a part, a payment, a restart, a new balance and a finished kit.
/// Leaves pictures and a list of accessibility problems in build/walk.
@MainActor
final class FirstDayTest: XCTestCase {
    private let app = XCUIApplication()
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
        try problems.joined(separator: "\n").write(to: folder.appending(path: "problems.txt"), atomically: true, encoding: .utf8)
    }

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
