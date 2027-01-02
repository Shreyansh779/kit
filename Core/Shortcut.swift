import Foundation

/// The shortcuts that tell Kit about money.
enum Shortcut: String, CaseIterable, Sendable { case paid, received, forgot }

extension Ledger {
    /// The first one that isn't there yet, as far as Kit knows.
    var missingShortcut: Shortcut? {
        Shortcut.allCases.first { !isReady($0) }
    }

    func isReady(_ shortcut: Shortcut) -> Bool {
        lastRun(of: shortcut) != nil || made?.contains(shortcut.rawValue) == true || shortcut == .paid && usedDoubleTap
    }

    func lastRun(of shortcut: Shortcut) -> Date? { runs?[shortcut.rawValue] }
}
