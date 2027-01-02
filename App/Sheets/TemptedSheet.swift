import SwiftUI

/// A pause before buying on impulse: what the price means, and a question about it tomorrow.
struct TemptedSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var price = ""
    @State private var isBlocked = false

    var body: some View {
        PanelSheet {
            Heading(text: "Wait a\nday?", size: 30)
            Text("If you still want it tomorrow, it’s probably worth it.").foregroundStyle(.quietInk).padding(.top, 8)
            WordField(label: "What is it?", example: "Sneakers", text: $name).padding(.top, 16)
            AmountField(label: "What does it cost?", text: $price).padding(.top, 10)
            if let amount = paise(price) {
                Text(store.ledger.weigh(amount))
                    .font(.text(17, .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(.peach, in: .rect(cornerRadius: 18))
                    .padding(.top, 16)
            }
            if isBlocked { NotificationsOff().padding(.top, 10) }
            Button("Ask me tomorrow", action: wait).buttonStyle(.big).disabled(name.isEmpty || paise(price) == nil).padding(.top, 20)
            Button("Close") { dismiss() }.buttonStyle(.quiet)
        }
    }

    private func wait() {
        guard let amount = paise(price) else { return }
        Task {
            isBlocked = await !Reminders.areAllowed()
            guard !isBlocked else { return }
            Reminders.askTomorrow("Still want the \(name)?", "\(rupees(amount)). \(store.ledger.weigh(amount))")
            dismiss()
        }
    }
}
