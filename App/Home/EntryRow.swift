import SwiftUI

/// One payment, or money that came in or went into a kit. Tapping opens it.
struct EntryRow: View {
    @Environment(Store.self) private var store
    let entry: Entry
    @Binding var panel: Panel?
    /// For Home, where a payment from an older day can stand between today's.
    var showsDay = false

    var body: some View {
        Button { panel = .entry(entry, isNew: false) } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(.text(17, .bold))
                    Text(note).font(.text(15)).foregroundStyle(.softInk)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(entry.kind == .received ? "+\(rupees(entry.amount))" : rupees(entry.amount)).font(.text(19, .heavy))
            }
            .multilineTextAlignment(.leading)
            .frame(minHeight: 60)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var title: String {
        let goal = store.ledger.goals.first { $0.id == entry.goal }?.name
        return switch entry.kind {
        case .saved: goal.map { "\($0) kit" } ?? "Saved"
        case .received: entry.name ?? "Money in"
        case .paid: entry.name ?? goal ?? "Payment"
        }
    }

    private var note: String {
        let what = switch entry.kind {
        case .saved: "Saved"
        case .received: "Money in"
        case .paid: entry.goal == nil ? entry.purpose?.name ?? "Payment" : "From your kit"
        }
        let day = showsDay && entry.added != nil ? " on \(entry.date.formatted(.dateTime.day().month(.wide)))" : ""
        return "\(what)\(day) at \(entry.date.formatted(date: .omitted, time: .shortened))"
    }
}
