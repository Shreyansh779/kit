import SwiftUI

/// One small thing to skip, and a reminder just before the usual time.
struct TipCard: View {
    @Environment(Store.self) private var store
    let tip: Tip
    @State private var isBlocked = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(tip.title).font(.text(21, .heavy)).accessibilityAddTraits(.isHeader)
            Text(gain).foregroundStyle(.quietInk).padding(.top, 6)
            Button(action: toggle) { Text(isOn ? "Reminder on for \(clock(tip.remindAt))" : "Remind me at \(clock(tip.remindAt))") }
                .buttonStyle(.small)
                .padding(.top, 12)
            if isBlocked { NotificationsOff().padding(.top, 10) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(.white, in: .rect(cornerRadius: 24))
    }

    private var isOn: Bool { store.ledger.tipUntil.map { $0 > store.now } ?? false }

    private var gain: String {
        let keeps = "That keeps \(rupees(tip.keeps))"
        guard let goal = store.ledger.currentGoal else { return "\(keeps)." }
        let progress = store.ledger.progress(goal)
        guard !progress.isDone, tip.keeps >= progress.need else { return "\(keeps) for your \(goal.name) kit." }
        return "\(keeps), enough for the \(KitShelf.shared.art(goal.kit).kit.parts[progress.parts].name)."
    }

    private func toggle() {
        guard !isOn else {
            Reminders.follow(nil, from: store.now)
            store.change { $0.tipUntil = nil }
            return
        }
        Task {
            isBlocked = await !Reminders.areAllowed()
            guard !isBlocked else { return }
            Reminders.follow(tip, from: .now)
            store.change { $0.tipUntil = .now.addingTimeInterval(7 * 86_400) }
        }
    }
}
