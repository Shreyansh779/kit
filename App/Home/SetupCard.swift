import SwiftUI

/// Asks about the next thing that isn't set up, one at a time. When all of it is, it says what to do after paying.
struct SetupCard: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?
    /// "Later" keeps it quiet for a day, and then the next question gets its turn.
    @AppStorage("quietUntil") private var quietUntil = 0.0
    @AppStorage("putOff") private var putOff: SetupStep?

    var body: some View {
        if let step = store.ledger.nextStep(after: putOff), store.now.timeIntervalSince1970 >= quietUntil {
            HStack(spacing: 0) {
                Text(step.question).font(.text(16, .semibold)).frame(maxWidth: .infinity, alignment: .leading).padding(.trailing, 12)
                Button("Yes") { panel = step.shortcut.map { .guide($0) } ?? .reminders }.buttonStyle(.orange)
                Button("Later", systemImage: "xmark") { wait(with: step) }
                    .labelStyle(.iconOnly)
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundStyle(.quietInk)
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
                    .buttonStyle(.plain)
            }
            .padding(.vertical, 10)
            .padding(.leading, 16)
            .padding(.trailing, 2)
            .background(.white, in: .rect(cornerRadius: 20))
        } else {
            HStack(spacing: 12) {
                Image(systemName: "iphone.radiowaves.left.and.right").font(.system(size: 22, weight: .semibold)).accessibilityHidden(true)
                Text("Just paid? Double-tap the back of your phone").font(.text(16, .semibold)).frame(maxWidth: .infinity, alignment: .leading)
                Button(store.ledger.isReady(.paid) ? "Try it" : "Set it up") { panel = .guide(.paid) }.buttonStyle(.orange)
            }
            .padding(10)
            .padding(.leading, 6)
            .background(.white, in: .rect(cornerRadius: 20))
        }
    }

    private func wait(with step: SetupStep) {
        putOff = step
        quietUntil = Date.now.timeIntervalSince1970 + 86_400
    }
}

private extension SetupStep {
    var question: String {
        switch self {
        case .reminders: "Want a nudge at night when money is left?"
        case .paid: "Kit can’t see what you pay yet. Fix that?"
        case .received: "Kit can’t see money come in yet. Fix that?"
        case .forgot: "Should Kit ask when you forget to double-tap?"
        }
    }
}
