import Foundation
import Testing
@testable import KitCore

private let tests = URL(filePath: #filePath).deletingLastPathComponent()

private func resource<T: Decodable>(_ name: String, as type: T.Type) throws -> T {
    try JSONDecoder().decode(type, from: Data(contentsOf: tests.deletingLastPathComponent().appending(path: "App/Resources/\(name)")))
}

@Test func everyKitIsComplete() throws {
    let kits = try resource("kits.json", as: [Kit].self)
    let words = try resource("words.json", as: [KitPicker.Words].self)
    #expect(kits.count >= 150)
    #expect(Set(kits.map(\.id)).count == kits.count)
    #expect(Set(words.map(\.kit)) == Set(kits.map(\.id)))
    #expect(words.allSatisfy { $0.words.count == $0.scores.count })
    for kit in kits {
        #expect(kit.parts.count == 10, "\(kit.id)")
        #expect(Set(kit.parts.map(\.name)).count == 10, "\(kit.id)")
        #expect(kit.parts.allSatisfy { !$0.shapes.isEmpty && $0.stub.count == 2 && $0.runner.count == 2 }, "\(kit.id)")
    }
}

/// picks.txt holds what Tools/pick.mjs picked for 180 goals people might type.
@Test func typedGoalsFindTheSameKitAsTheTool() throws {
    let picker = KitPicker(try resource("words.json", as: [KitPicker.Words].self))
    let lines = try String(contentsOf: tests.appending(path: "picks.txt"), encoding: .utf8).split(separator: "\n")
    #expect(lines.count >= 180)
    for line in lines {
        let pair = line.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        #expect(picker.pick(pair[0]) ?? "" == pair[1], "\(pair[0])")
    }
}

@Test func goalsFromBeforeAnUpdateFindTheirNewKit() throws {
    let picker = KitPicker(try resource("words.json", as: [KitPicker.Words].self))
    var ledger = Ledger()
    ledger.goals = [("Valorant skin", "piggy bank"), ("Emergency money", "piggy bank"), ("Hoodie", "sofa")].map { Goal(name: $0, kit: $1, price: 1_800_00) }
    ledger.lookForKits(outOf: 208, pick: picker.pick)
    #expect(ledger.goals.map(\.kit) == ["rifle skin", "piggy bank", "sofa"])

    // Picked by hand afterwards, with no new kits since.
    ledger.goals[0].kit = "piggy bank"
    ledger.lookForKits(outOf: 208, pick: picker.pick)
    #expect(ledger.goals[0].kit == "piggy bank")
}
