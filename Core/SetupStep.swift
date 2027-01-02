/// What Kit asks to set up, in this order. All but the first are shortcuts.
enum SetupStep: String, CaseIterable, Sendable {
    case reminders, paid, received, forgot

    var shortcut: Shortcut? { Shortcut(rawValue: rawValue) }
}

extension Ledger {
    /// The next step that isn't done. One that was put off waits until the others had their turn.
    func nextStep(after putOff: SetupStep?) -> SetupStep? {
        let all = SetupStep.allCases
        let start = putOff.flatMap { all.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
        return (all[start...] + all[..<start]).first { step in step.shortcut.map { !isReady($0) } ?? (nudges == nil) }
    }
}
