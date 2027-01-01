import SwiftUI

struct AccountRow: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?

    var body: some View {
        Button { panel = .balance } label: {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("In your account").font(.text(15)).foregroundStyle(.softInk)
                    Text(rupees(store.ledger.balance)).font(.display(26)).tracking(-0.8)
                }
                Spacer()
                if let checked = store.ledger.checked {
                    Text("Checked\n\(checked.spoken(from: store.now))").font(.text(14)).foregroundStyle(.softInk).multilineTextAlignment(.trailing)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Type what your bank shows")
    }
}
