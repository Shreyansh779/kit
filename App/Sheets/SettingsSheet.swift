import SwiftUI

struct SettingsSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Binding var panel: Panel?
    @State private var month = typed(Store.shared.ledger.budget)

    var body: some View {
        PanelSheet {
            Heading(text: "Settings", size: 30)
            Text("Money for a month").font(.text(17, .bold)).padding(.top, 18)
            Text("Spending and saving both come out of this.").foregroundStyle(.quietInk)
            AmountField(label: "Money for a month", text: $month).padding(.top, 10)
            if let amount = paise(month) { Text(Ledger.dayLine(for: amount, now: store.now)).font(.text(17, .bold)).padding(.top, 12) }
            Button("Save", action: save).buttonStyle(.big).disabled(paise(month) == nil).padding(.top, 22)
            Button("Reminders") { panel = .reminders }.buttonStyle(.quiet).padding(.top, 6)
            Button("Shortcuts that catch your money") { panel = .guide(.paid) }.buttonStyle(.quiet)
        }
    }

    private func save() {
        guard let budget = paise(month) else { return }
        store.change { $0.budget = budget }
        if !store.isInTrouble { dismiss() }
    }
}
