import Foundation
import Testing
@testable import KitCore

/// What sideloading can turn the app's ID into.
private let kit = "app.example.kit.ABCDE12345"
private let apps = [["BundleIdentifier": "com.example.pay", "Name": "Pay", "TeamIdentifier": "ABCDE12345"], ["BundleIdentifier": "com.example.bank"]]

private func contents(_ shortcut: Shortcut) throws -> [String: Any] {
    let file = try shortcut.file(for: kit, watching: apps)
    return try PropertyListSerialization.propertyList(from: file, format: nil) as? [String: Any] ?? [:]
}

private func steps(_ shortcut: [String: Any]) -> [[String: Any]] { shortcut["WFWorkflowActions"] as? [[String: Any]] ?? [] }

private func inputs(_ step: [String: Any]?) -> [String: Any] { step?["WFWorkflowActionParameters"] as? [String: Any] ?? [:] }

@Test(arguments: [
    (Shortcut.paid, ["is.workflow.actions.takescreenshot", "\(kit).ReadScreenIntent"]),
    (.received, ["WFNotificationTrigger", "\(kit).MoneyInIntent", "__enabled__"]),
    (.forgot, ["WFAppInFocusTrigger", "\(kit).AskPaymentIntent", "__enabled__"]),
])
func readyMadeShortcutsDoTheRightThing(shortcut: Shortcut, parts: [String]) throws {
    let file = try shortcut.file(for: kit, watching: apps)
    #expect(try Shortcut.parts(in: file) == parts)
}

@Test func theScreenshotReachesKit() throws {
    let steps = try steps(contents(.paid))
    let id = try #require(inputs(steps.first)["UUID"] as? String)
    let picture = inputs(steps.last)["screenshot"] as? [String: Any]
    #expect((picture?["Value"] as? [String: String])?["OutputUUID"] == id)
    let app = inputs(steps.last)["AppIntentDescriptor"] as? [String: String]
    #expect(app?["BundleIdentifier"] == kit)
    #expect(app?["AppIntentIdentifier"] == "ReadScreenIntent")
}

@Test(arguments: [(Shortcut.received, "SelectedApps"), (.forgot, "WFSelectedApps")])
func automationsWatchTheApps(shortcut: Shortcut, list: String) throws {
    let made = try contents(shortcut)
    let trigger = try #require((made["WFWorkflowTriggers"] as? [[String: Any]])?.first)
    let settings = trigger["WFTriggerSerializedParameters"] as? [String: Any]
    #expect(settings?[list] as? [[String: String]] == apps)
    // The switch on the page has to belong to this automation, and has to start without an answer.
    let question = try #require((made["WFWorkflowImportQuestions"] as? [[String: String]])?.first)
    let id = try #require(trigger["WFTriggerUUID"] as? String)
    #expect(question["TriggerUUID"] == id)
    #expect(question["DefaultValue"] == nil)
}

@Test func theNotificationReachesKit() throws {
    let message = try inputs(steps(contents(.received)).first)["message"] as? [String: Any]
    let words = message?["Value"] as? [String: Any]
    #expect(words?["string"] as? String == "\u{FFFC}")
    #expect((words?["attachmentsByRange"] as? [String: [String: String]])?["{0, 1}"]?["Type"] == "TriggerOutput")
}

@Test func aChangedCopyIsNoticed() throws {
    let parts = try Shortcut.parts(in: Shortcut.paid.file(for: kit, watching: []))
    var copy = try contents(.paid)
    func partsOfCopy() throws -> [String] { try Shortcut.parts(in: PropertyListSerialization.data(fromPropertyList: copy, format: .xml, options: 0)) }
    // Signing leaves out empty lists and writes its own version.
    copy["WFWorkflowTriggers"] = nil
    copy["WFWorkflowImportQuestions"] = nil
    copy["WFWorkflowClientVersion"] = "1"
    #expect(try partsOfCopy() == parts)
    copy["WFWorkflowActions"] = steps(copy) + [["WFWorkflowActionIdentifier": "is.workflow.actions.downloadurl"]]
    #expect(try partsOfCopy() != parts)
    #expect(throws: (any Error).self) { try Shortcut.parts(in: Data("<html>".utf8)) }
}

@Test func theLinkIsInTheSignature() {
    func name(_ text: String) -> Data { Data([0x06, 0x03, 0x55, 0x04, 0x03, 0x0C, UInt8(text.utf8.count)]) + Data(text.utf8) }
    let number = "0123456789abcdef0123456789abcdef"
    let start = Data("AEA1".utf8) + Data([0, 0, 0, 0, 0xFF, 0xE2, 0x82, 0x30])
    // A certificate names who issued it first. This name is just as long as the number.
    let issuer = name("Apple Example Authority Group 32")
    #expect(Shortcut.number(in: start + issuer + Data([0xC3]) + name(number) + name("Apple Example Root")) == number)
    #expect(Shortcut.number(in: start + issuer) == nil)
    #expect(Shortcut.number(in: Data("<html>\(number)</html>".utf8)) == nil)
}

@Test func iCloudSaysWhereTheCopyIs() throws {
    let record = Data(#"{"fields": {"name": {"value": "I paid"}, "shortcut": {"value": {"size": 9, "downloadURL": "https://icloud.example.com/B/abc/${f}?o=1&k=2"}}}}"#.utf8)
    #expect(try JSONDecoder().decode(SharedShortcut.self, from: record).address == "https://icloud.example.com/B/abc/copy?o=1&k=2")
}
