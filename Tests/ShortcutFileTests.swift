import Foundation
import Testing
@testable import KitCore

/// What sideloading can turn the app's ID into.
private let kit = "app.example.kit.ABCDE12345"
private let apps = [["BundleIdentifier": "com.example.pay", "Name": "Pay", "TeamIdentifier": "ABCDE12345"], ["BundleIdentifier": "com.example.bank"]]
/// Trial.plist is a made-up shortcut. Trial.shortcut is what Shortcuty made of it on 2 January 2027.
private let trial = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Trial.shortcut")

private func contents(_ shortcut: Shortcut) throws -> [String: Any] {
    let file = try shortcut.file(for: kit, watching: apps)
    return try PropertyListSerialization.propertyList(from: file, format: nil) as? [String: Any] ?? [:]
}

private func list(_ name: String, in shortcut: [String: Any]) -> [[String: Any]] { shortcut[name] as? [[String: Any]] ?? [] }

private func inputs(_ step: [String: Any]?) -> [String: Any] { step?["WFWorkflowActionParameters"] as? [String: Any] ?? [:] }

@Test(arguments: [
    (Shortcut.paid, [], ["is.workflow.actions.takescreenshot", "\(kit).ReadScreenIntent"]),
    (.received, ["WFNotificationTrigger"], ["\(kit).MoneyInIntent"]),
    (.forgot, ["WFAppInFocusTrigger"], ["\(kit).AskPaymentIntent"]),
])
func readyMadeShortcutsDoTheRightThing(shortcut: Shortcut, triggers: [String], steps: [String]) throws {
    let made = try contents(shortcut)
    #expect(list("WFWorkflowTriggers", in: made).map { $0["WFTriggerIdentifier"] as? String } == triggers)
    #expect(list("WFWorkflowActions", in: made).map { $0["WFWorkflowActionIdentifier"] as? String } == steps)
    // Only an automation has something to switch on.
    #expect(list("WFWorkflowImportQuestions", in: made).count == triggers.count)
}

@Test func theScreenshotReachesKit() throws {
    let steps = try list("WFWorkflowActions", in: contents(.paid))
    let id = try #require(inputs(steps.first)["UUID"] as? String)
    let picture = inputs(steps.last)["screenshot"] as? [String: Any]
    #expect((picture?["Value"] as? [String: String])?["OutputUUID"] == id)
    let app = inputs(steps.last)["AppIntentDescriptor"] as? [String: String]
    #expect(app?["BundleIdentifier"] == kit)
    #expect(app?["AppIntentIdentifier"] == "ReadScreenIntent")
}

@Test(arguments: [(Shortcut.received, "SelectedApps"), (.forgot, "WFSelectedApps")])
func automationsWatchTheApps(shortcut: Shortcut, name: String) throws {
    let made = try contents(shortcut)
    let trigger = try #require(list("WFWorkflowTriggers", in: made).first)
    let settings = trigger["WFTriggerSerializedParameters"] as? [String: Any]
    #expect(settings?[name] as? [[String: String]] == apps)
    // The switch on the page has to belong to this automation, and has to start without an answer.
    let question = try #require(list("WFWorkflowImportQuestions", in: made).first)
    let id = try #require(trigger["WFTriggerUUID"] as? String)
    #expect(question["TriggerUUID"] as? String == id)
    #expect(question["DefaultValue"] == nil)
}

@Test func theNotificationReachesKit() throws {
    let message = try inputs(list("WFWorkflowActions", in: contents(.received)).first)["message"] as? [String: Any]
    let words = message?["Value"] as? [String: Any]
    #expect(words?["string"] as? String == "\u{FFFC}")
    #expect((words?["attachmentsByRange"] as? [String: [String: String]])?["{0, 1}"]?["Type"] == "TriggerOutput")
}

@Test func aChangedCopyIsNoticed() throws {
    let file = try Shortcut.paid.file(for: kit, watching: [])
    var copy = try #require(PropertyListSerialization.propertyList(from: file, format: nil) as? [String: Any])
    func isSame() throws -> Bool { try Shortcut.parts(in: PropertyListSerialization.data(fromPropertyList: copy, format: .xml, options: 0)) == Shortcut.parts(in: file) }
    // Signing writes its own version, and may leave out empty lists.
    copy["WFWorkflowClientVersion"] = "1"
    copy["WFWorkflowTriggers"] = nil
    #expect(try isSame())
    let steps = list("WFWorkflowActions", in: copy)
    copy["WFWorkflowActions"] = steps + [["WFWorkflowActionIdentifier": "is.workflow.actions.downloadurl"]]
    #expect(try !isSame())
    copy["WFWorkflowActions"] = [steps[0], steps[1].merging(["WFWorkflowActionParameters": ["UUID": "other"]]) { $1 }]
    #expect(try !isSame())
}

@Test func aSignedFileHoldsWhatWasSent() throws {
    let sent = try Shortcut.parts(in: Data(contentsOf: trial.deletingPathExtension().appendingPathExtension("plist")))
    #expect(sent.firstObject as? [String] == ["WFNotificationTrigger"])
    #expect(try Shortcut.parts(in: Shortcut.contents(ofSigned: trial)) == sent)
}

@Test func aDamagedFileDoesNotOpen() throws {
    let file = URL.temporaryDirectory.appending(path: "\(UUID()).shortcut")
    defer { try? FileManager.default.removeItem(at: file) }
    var bytes = try Data(contentsOf: trial)
    bytes[bytes.count / 2] ^= 1
    for wrong in [bytes, Data("<html>Just a moment</html>".utf8)] {
        try wrong.write(to: file)
        #expect(throws: (any Error).self) { try Shortcut.contents(ofSigned: file) }
    }
}
