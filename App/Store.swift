import SwiftUI

/// The ledger, kept in one file on the phone. Shortcuts run inside the app, so they use this too.
@MainActor @Observable
final class Store {
    static let shared = Store()

    private(set) var ledger = Ledger()
    /// The moment the screens count from.
    private(set) var now = Date.now
    /// What to tell the person when the file can't be read or written.
    private(set) var trouble: String?
    var isInTrouble: Bool {
        get { trouble != nil }
        set { if !newValue { trouble = nil } }
    }

    /// Nil for the made-up data in pictures, which is never saved.
    @ObservationIgnored private let file: URL?
    /// Nothing is written until the file was read, so one that can't be opened is never lost.
    @ObservationIgnored private var isLoaded = false

    private init() {
        #if DEBUG
        if let demo = Demo.ledger {
            file = nil
            ledger = demo
            now = Demo.now
            isLoaded = true
            return
        }
        #endif
        file = URL.applicationSupportDirectory.appending(path: "ledger.json")
        load()
    }

    /// Runs whenever the app comes to the front.
    func refresh() {
        guard file != nil else { return }
        if !isLoaded { load() }
        now = .now
    }

    /// Changes the ledger and saves it. Keeps the old one when that fails.
    @discardableResult
    func change<Result>(_ edit: (inout Ledger) -> Result) -> Result {
        refresh()
        var next = ledger
        let result = edit(&next)
        guard isLoaded, next != ledger else { return result }
        do {
            if let file {
                try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
                try JSONEncoder().encode(next).write(to: file, options: .atomic)
            }
            ledger = next
            trouble = nil
            if file != nil { Reminders.planEvenings(for: next) }
        } catch {
            trouble = "Kit couldn’t save that. Check that your iPhone has space left, then try again."
        }
        return result
    }

    /// Puts money aside for a kit. Extra money doesn't use up today's.
    func save(_ amount: Int, for goal: Goal, extra: Bool = false) {
        refresh()
        change { $0.add(Entry(kind: .saved, amount: amount, date: now, goal: goal.id, extra: extra)) }
    }

    /// Remembers that a shortcut works.
    func ran(_ shortcut: Shortcut) {
        change { $0.runs = ($0.runs ?? [:]).merging([shortcut.rawValue: .now]) { $1 } }
    }

    /// Saves what was on a payment screen, and says what came of it.
    func take(_ screen: Screen?) -> Receipt {
        let receipt = change { $0.take(screen) }
        return trouble.map { Receipt(message: $0) } ?? receipt
    }

    /// Throws what went wrong when the last change wasn't saved.
    func confirm() throws {
        if let trouble { throw SaveError(message: trouble) }
    }

    private func load() {
        guard let file else { return }
        do {
            ledger = try JSONDecoder().decode(Ledger.self, from: Data(contentsOf: file))
            (isLoaded, trouble) = (true, nil)
        } catch CocoaError.fileReadNoSuchFile {
            isLoaded = true
        } catch {
            trouble = "Kit couldn’t open your saved money, so nothing was changed. Close the app and open it again."
        }
    }
}
