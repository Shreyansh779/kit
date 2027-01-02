import SwiftUI

/// Asks about the next thing that isn't set up, one at a time. When all of it is, it says what to do after paying.
struct SetupCard: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?
    /// "Later" keeps it quiet for a day.
    @AppStorage("quietUntil") private var quietUntil = 0.0

    var body: some View {
        if let question, store.now.timeIntervalSince1970 >= quietUntil {
            HStack(spacing: 0) {
                Text(question.text).font(.text(16, .semibold)).frame(maxWidth: .infinity, alignment: .leading).padding(.trailing, 12)
                Button("Yes") { panel = question.panel }.buttonStyle(.orange)
                Button("Later", systemImage: "xmark", action: wait)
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

    private var question: (text: String, panel: Panel)? {
        switch store.ledger.missingShortcut {
        case .paid?: ("Kit can’t see what you pay yet. Fix that?", .guide(.paid))
        case .received?: ("Kit can’t see money come in yet. Fix that?", .guide(.received))
        case .forgot?: ("Should Kit ask when you forget to double-tap?", .guide(.forgot))
        case nil: store.ledger.nudges == nil ? ("Want a nudge at night when money is left?", .reminders) : nil
        }
    }

    private func wait() { quietUntil = Date.now.timeIntervalSince1970 + 86_400 }
}
