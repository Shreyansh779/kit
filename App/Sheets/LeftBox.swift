import SwiftUI

/// What a new payment leaves for today, and whether the next part still fits.
struct LeftBox: View {
    @Environment(Store.self) private var store
    let payment: Entry

    var body: some View {
        let before = store.ledger.leftToday(now: store.now)
        let after = leftAfter
        HStack(spacing: 14) {
            if let next, next.need <= before {
                FittedPath(drawing: next.part.silhouette, box: next.part.plan.box)
                    .fill(.ground)
                    .stroke(.ink, lineWidth: 1.5)
                    .frame(width: 30, height: 40)
                    .accessibilityHidden(true)
                Text("\(leaves(after)) \(next.need <= after ? "You can still afford the \(next.part.plan.name)." : "The \(next.part.plan.name) will wait until tomorrow.")")
            } else {
                Text(leaves(after))
            }
        }
        .font(.text(16, .semibold))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.peach, in: .rect(cornerRadius: 18))
    }

    private var leftAfter: Int {
        var ledger = store.ledger
        ledger.add(payment)
        return ledger.leftToday(now: store.now)
    }

    /// The next part of the kit on Home and what it still costs.
    private var next: (part: KitArt.Part, need: Int)? {
        guard let goal = store.ledger.currentGoal else { return nil }
        let progress = store.ledger.progress(goal)
        return progress.isDone ? nil : (KitShelf.shared.art(goal.kit).parts[progress.parts], progress.need)
    }

    private func leaves(_ left: Int) -> String {
        left < 0 ? "That puts you \(rupees(-left)) over for today." : "That leaves \(rupees(left)) today."
    }
}
