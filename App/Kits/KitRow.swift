import SwiftUI

struct KitRow: View {
    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var textSize
    let goal: Goal
    @Binding var panel: Panel?

    var body: some View {
        let progress = store.ledger.progress(goal)
        let art = KitShelf.shared.art(goal.kit)
        // A hundred rupees at a time, or whatever is left of today or of the price.
        let amount = min(100_00, store.ledger.leftToday(now: store.now) / 100 * 100, goal.price - progress.saved)
        let heading = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        VStack(alignment: .leading, spacing: 12) {
            Button { panel = .goal(goal) } label: {
                VStack(spacing: 8) {
                    heading {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(goal.name).font(.text(21, .heavy)).multilineTextAlignment(.leading)
                            Image(systemName: "chevron.right").font(.system(size: 13, weight: .heavy)).accessibilityHidden(true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(rupees(progress.saved)) of \(rupees(goal.price))").font(.text(17, .semibold))
                    }
                    PartTiles(art: art, progress: progress)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens this kit")
            HStack(spacing: 12) {
                Text(progress.isDone ? "All ten parts are on" : "Next, the \(art.kit.parts[progress.parts].name)").font(.text(16)).foregroundStyle(.softInk)
                Spacer()
                if progress.isDone {
                    Button("I bought it", action: buy).buttonStyle(.small)
                } else {
                    Button("Add \(rupees(amount < 1 ? 100_00 : amount))") { store.save(amount, for: goal) }.buttonStyle(.small).disabled(amount < 1)
                }
            }
        }
    }

    private func buy() {
        panel = .entry(Entry(kind: .paid, amount: goal.price, date: .now, goal: goal.id), isNew: true)
    }
}
