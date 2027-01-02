/// What can slide up over the screens.
enum Panel: Identifiable {
    case entry(Entry, isNew: Bool)
    /// Nil to start a new one.
    case goal(Goal?)
    case guide(Shortcut)
    case balance, history, reminders, settings, tempted

    var id: String {
        switch self {
        case .entry(let entry, _): entry.id.uuidString
        case .goal(let goal): goal?.id.uuidString ?? "new goal"
        case .balance: "balance"
        case .history: "history"
        case .guide: "guide"
        case .reminders: "reminders"
        case .settings: "settings"
        case .tempted: "tempted"
        }
    }
}
