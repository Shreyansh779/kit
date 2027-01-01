import SwiftUI

/// One kit: put extra money in it, change it, or delete it.
struct KitSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    let goal: Goal
    @State private var draft: GoalDraft
    @State private var extra = ""
    @State private var isEditing = false
    @State private var isDeleting = false

    init(goal: Goal) {
        self.goal = goal
        _draft = State(initialValue: GoalDraft(name: goal.name, price: typed(goal.price), kit: goal.kit))
    }

    var body: some View {
        let progress = store.ledger.progress(goal)
        let purchase = store.ledger.purchase(of: goal)
        PanelSheet {
            Heading(text: "\(goal.name) kit", size: 30)
            Text(purchase.map { "You bought it for \(rupees($0.amount))." } ?? "\(rupees(progress.saved)) of \(rupees(goal.price)) saved.").foregroundStyle(.quietInk).padding(.top, 8)
            if isEditing {
                GoalForm(draft: $draft).padding(.top, 16)
                Button("Save changes", action: saveChanges).buttonStyle(.big).disabled(draft.goal == nil).padding(.top, 20)
            } else {
                KitPicture(art: KitShelf.shared.art(goal.kit))
                    .padding(20)
                    .frame(height: 190)
                    .frame(maxWidth: .infinity)
                    .background(.ground, in: .rect(cornerRadius: 24))
                    .padding(.top, 16)
                if purchase == nil {
                    if !progress.isDone {
                        Text("Got extra money?").font(.text(17, .bold)).padding(.top, 20)
                        Text("It goes into this kit and leaves today’s money alone.").foregroundStyle(.quietInk)
                        HStack(spacing: 10) {
                            AmountField(label: "Extra money", text: $extra)
                            Button("Add", action: addExtra).buttonStyle(.small).disabled(paise(extra) == nil)
                        }
                        .padding(.top, 10)
                    }
                    VStack(spacing: 0) {
                        if store.ledger.currentGoal?.id != goal.id { Button("Show this one on Home", action: showFirst) }
                        Button("Change the name, price or kit") { isEditing = true }
                    }
                    .buttonStyle(.quiet)
                    .padding(.top, 14)
                }
                Button("Delete this kit") { isDeleting = true }
                    .buttonStyle(.quiet)
                    .confirmationDialog("Delete the \(goal.name) kit?", isPresented: $isDeleting, titleVisibility: .visible) {
                        Button("Delete it", role: .destructive, action: delete)
                    } message: {
                        Text("The money you saved stays in your account.")
                    }
            }
        }
    }

    private func addExtra() {
        guard let amount = paise(extra) else { return }
        store.save(amount, for: goal, extra: true)
        close()
    }

    private func showFirst() {
        store.change { $0.showFirst(goal) }
        close()
    }

    private func saveChanges() {
        guard var changed = draft.goal else { return }
        changed.id = goal.id
        store.change { ledger in
            if let index = ledger.goals.firstIndex(where: { $0.id == goal.id }) { ledger.goals[index] = changed }
        }
        close()
    }

    private func delete() {
        store.change { $0.remove(goal) }
        close()
    }

    private func close() {
        if !store.isInTrouble { dismiss() }
    }
}
