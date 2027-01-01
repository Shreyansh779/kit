/// What can slide up over the screens.
enum Panel: Identifiable {
    case entry(Entry, isNew: Bool)
    /// Nil to start a new one.
    case goal(Goal?)
    case balance, history, guide, settings

    var id: String {
        switch self {
        case .entry(let entry, _): entry.id.uuidString
        case .goal(let goal): goal?.id.uuidString ?? "new goal"
        case .balance: "balance"
        case .history: "history"
        case .guide: "guide"
        case .settings: "settings"
        }
    }
}
