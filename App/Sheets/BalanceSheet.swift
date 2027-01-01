import SwiftUI

struct BalanceSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""

    var body: some View {
        PanelSheet {
            Heading(text: "What does your\nbank show?", size: 30)
            Text("If money moved without Kit knowing, it will ask you about the difference.").foregroundStyle(.quietInk).padding(.top, 8)
            AmountField(label: "Balance", text: $text, isFirst: true).padding(.top, 16)
            Button("Save balance", action: save).buttonStyle(.big).disabled(balance(text) == nil).padding(.top, 16)
            Button("Not now") { dismiss() }.buttonStyle(.quiet)
        }
    }

    private func save() {
        guard let shown = balance(text) else { return }
        store.change { $0.check(shown, at: .now) }
        if !store.isInTrouble { dismiss() }
    }
}
