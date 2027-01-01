import SwiftUI

/// Until it is set up, the way to the guide. After that, a reminder of what to do.
struct DoubleTapCard: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "iphone.radiowaves.left.and.right").font(.system(size: 22, weight: .semibold)).accessibilityHidden(true)
            Text("Just paid? Double-tap the back of your phone").font(.text(16, .semibold)).frame(maxWidth: .infinity, alignment: .leading)
            Button(store.ledger.usedDoubleTap ? "Try it" : "Set it up") { panel = .guide }.buttonStyle(.orange)
        }
        .padding(10)
        .padding(.leading, 6)
        .background(.white, in: .rect(cornerRadius: 20))
    }
}
