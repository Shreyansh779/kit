import SwiftUI

/// All the kits that come with the app.
@MainActor
final class KitShelf {
    static let shared = KitShelf()

    let kits: [Kit]
    let picker: KitPicker
    /// Parsed drawings, kept once they have been used.
    private var drawn: [Kit.ID: KitArt] = [:]

    private init() {
        kits = Self.load("kits")
        picker = KitPicker(Self.load("words"))
    }

    /// Falls back to the piggy bank, which fits any goal.
    func art(_ id: Kit.ID) -> KitArt {
        if let art = drawn[id] { return art }
        let art = KitArt(kits.first { $0.id == id } ?? kits.first { $0.id == "piggy bank" } ?? kits[0])
        drawn[id] = art
        return art
    }

    private static func load<T: Decodable>(_ name: String) -> T {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url), let value = try? JSONDecoder().decode(T.self, from: data)
        else { fatalError("\(name).json is missing from the app or can't be read") }
        return value
    }
}
