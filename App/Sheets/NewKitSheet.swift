import SwiftUI

struct NewKitSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft = GoalDraft()

    var body: some View {
        PanelSheet {
            Heading(text: "What do you\nwant next?", size: 30).padding(.bottom, 16)
            GoalForm(draft: $draft)
            Button("Start this kit", action: start).buttonStyle(.big).disabled(draft.goal == nil).padding(.top, 20)
            Button("Not now") { dismiss() }.buttonStyle(.quiet)
        }
    }

    private func start() {
        guard let goal = draft.goal else { return }
        store.change { $0.goals.append(goal) }
        if !store.isInTrouble { dismiss() }
    }
}
