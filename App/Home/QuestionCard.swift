import SwiftUI

/// Asks about money that moved without a name or a reason.
struct QuestionCard: View {
    @Environment(Store.self) private var store
    let entry: Entry
    @Binding var panel: Panel?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button { panel = .entry(entry, isNew: false) } label: {
                Text(question).font(.text(17, .bold)).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens it")
            if entry.kind == .received {
                SenderChips(chosen: nil) { sender in answer { $0.name = sender } }
            } else {
                PurposeChips(chosen: nil) { purpose in answer { $0.purpose = purpose } }
            }
        }
        .padding(16)
        .background(.white, in: .rect(cornerRadius: 20))
    }

    private var question: String {
        let amount = rupees(entry.amount)
        if entry.kind == .received { return "\(amount) came in. Who sent it?" }
        return "\(amount) \(entry.name.map { "to \($0)" } ?? "went out"). What was it for?"
    }

    private func answer(_ edit: (inout Entry) -> Void) {
        var answered = entry
        edit(&answered)
        store.change { $0.update(answered) }
    }
}
