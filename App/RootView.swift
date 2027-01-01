import SwiftUI

struct RootView: View {
    @Environment(Store.self) private var store

    var body: some View {
        @Bindable var store = store
        ZStack {
            if store.ledger.started == nil {
                SetupView()
            } else {
                MainView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ground)
        .foregroundStyle(.ink)
        .font(.text(17))
        .tint(.ink)
        .monospacedDigit()
        .alert("Something went wrong", isPresented: $store.isInTrouble) {
            Button("OK") {}
        } message: {
            Text(store.trouble ?? "")
        }
    }
}
