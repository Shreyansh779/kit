import SwiftUI

/// What a payment was for. A kit that has enough in it can be the answer too.
struct PaymentChips: View {
    @Environment(Store.self) private var store
    /// The payment as typed so far.
    let payment: Entry
    @Binding var entry: Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What was it for?").font(.text(17, .bold)).accessibilityAddTraits(.isHeader)
            PurposeChips(chosen: entry.goal == nil ? entry.purpose : nil) { purpose in
                entry.purpose = purpose
                entry.goal = nil
            }
            ForEach(kits) { goal in
                Button("It’s my \(goal.name) kit") { entry.goal = entry.goal == goal.id ? nil : goal.id }.buttonStyle(.chip(isOn: entry.goal == goal.id))
            }
        }
    }

    private var kits: [Goal] {
        let likely = store.ledger.goals(for: payment)
        return store.ledger.goals.filter { $0.id == entry.goal || likely.contains($0) }
    }
}
