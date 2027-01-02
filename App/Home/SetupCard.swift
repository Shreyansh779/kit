import SwiftUI

/// Asks about the next thing that isn't set up, one at a time. When all of it is, it says what to do after paying.
struct SetupCard: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?
    /// "Later" keeps it quiet for a day.
    @AppStorage("quietUntil") private var quietUntil = 0.0

    var body: some View {
        if let question, store.now.timeIntervalSince1970 >= quietUntil {
            VStack(alignment: .leading, spacing: 12) {
                Text(question.text).font(.text(17, .bold)).accessibilityAddTraits(.isHeader)
                HStack(spacing: 8) {
                    Button("Yes, set it up") { panel = question.panel }.buttonStyle(.small)
                    Button("Later", action: wait).buttonStyle(.quiet)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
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
        case .paid?: ("Kit can’t see what you pay yet. Make the double-tap shortcut?", .guide(.paid))
        case .received?: ("Kit can’t see money coming in yet. Make that shortcut too?", .guide(.received))
        case .forgot?: ("Want Kit to ask when you forget to double-tap?", .guide(.forgot))
        case nil: store.ledger.nudges == nil ? ("Want a nudge in the evening when money is left?", .reminders) : nil
        }
    }

    private func wait() { quietUntil = Date.now.timeIntervalSince1970 + 86_400 }
}
