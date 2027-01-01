import SwiftUI

/// The kit being built, and the one button that moves it along.
struct HomeKit: View {
    @Environment(Store.self) private var store
    let goal: Goal
    @Binding var panel: Panel?

    private var progress: KitProgress { store.ledger.progress(goal) }
    /// The price of the next part, or whatever is left of today if that is less.
    private var amount: Int { min(progress.need, store.ledger.leftToday(now: store.now) / 100 * 100) }

    var body: some View {
        let art = KitShelf.shared.art(goal.kit)
        VStack(alignment: .leading, spacing: 0) {
            KitScene(name: goal.name, art: art, progress: progress).padding(.top, 10)
            if progress.isDone {
                Heading(text: "All ten parts\nare on").padding(.top, 18)
                Text("You saved \(rupees(goal.price)). Go and get it.").foregroundStyle(.softInk).padding(.top, 6)
                Button("I bought it", action: buy).buttonStyle(.big).padding(.top, 12)
            } else {
                Heading(text: "\(rupees(progress.need)) to the\n\(art.kit.parts[progress.parts].name)").padding(.top, 18)
                Text(store.ledger.leftLine(now: store.now)).foregroundStyle(.softInk).padding(.top, 6)
                Button(amount > 0 ? "Add \(rupees(amount)) from today" : "Nothing left to add today", action: add)
                    .buttonStyle(.big).disabled(amount < 1).padding(.top, 12)
            }
        }
    }

    private func add() { store.save(amount, for: goal) }

    private func buy() {
        panel = .entry(Entry(kind: .paid, amount: goal.price, date: .now, goal: goal.id), isNew: true)
    }
}
