import Foundation

/// The shortcuts that tell Kit about money.
enum Shortcut: String, CaseIterable, Sendable { case paid, received, forgot }

extension Ledger {
    /// Whether it is there, as far as Kit knows.
    func isReady(_ shortcut: Shortcut) -> Bool {
        lastRun(of: shortcut) != nil || made?.contains(shortcut.rawValue) == true || shortcut == .paid && usedDoubleTap
    }

    func lastRun(of shortcut: Shortcut) -> Date? { runs?[shortcut.rawValue] }
}
