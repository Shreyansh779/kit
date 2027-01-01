import SwiftUI

struct EntryHeading: View {
    @Environment(Store.self) private var store
    let entry: Entry
    let isNew: Bool
    let isTyping: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Heading(text: isTyping ? question : summary, size: 30)
            if let note { Text(note).foregroundStyle(.quietInk) }
        }
    }

    private var question: String {
        switch entry.kind {
        case .paid: "What did\nyou pay?"
        case .received: "What\ncame in?"
        case .saved: "How much\ndid you save?"
        }
    }

    private var summary: String {
        let amount = rupees(entry.amount)
        let kit = store.ledger.goals.first { $0.id == entry.goal }.map { "\($0.name) kit" }
        return switch entry.kind {
        case .paid: if let name = entry.name { "\(amount) to\n\(name)" } else if let kit { "\(amount) from\nyour \(kit)" } else { "\(amount)\nwent out" }
        case .received: if let name = entry.name { "\(amount) from\n\(name)" } else { "\(amount)\ncame in" }
        case .saved: "\(amount) for\nyour \(kit ?? "kit")"
        }
    }

    private var note: String? {
        if isNew { return entry.goal == nil ? nil : "This comes out of the kit, not out of today’s money." }
        if entry.gap { return "Found when you checked your balance." }
        return entry.date.formatted(date: .abbreviated, time: .shortened)
    }
}
