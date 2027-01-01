import SwiftUI

/// Three questions, one at a time, before the first use.
struct SetupView: View {
    @Environment(Store.self) private var store
    @State private var step = 1
    @State private var account = ""
    @State private var month = ""
    @State private var draft = GoalDraft()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    if step > 1 { Button("Back", systemImage: "chevron.left") { step -= 1 }.buttonStyle(.square) }
                    Text("Step \(step) of 3").font(.text(17, .bold))
                }
                .frame(minHeight: 44)
                .padding(.bottom, 24)
                switch step {
                case 1:
                    SetupQuestion(title: "How much is in\nyour account?", note: "Kit can’t look inside your bank. Tell it once, and it keeps count from there.") {
                        AmountField(label: "Money in your account", text: $account, fill: .white, isFirst: true)
                    }
                case 2:
                    SetupQuestion(title: "How much can you\nuse in a month?", note: "For spending and saving together. Kit splits it over the days.") {
                        AmountField(label: "Money for a month", text: $month, fill: .white, isFirst: true)
                        if let amount = paise(month) { Text("That’s about \(rupees(amount / 3000 * 100)) a day.").font(.text(17, .bold)) }
                    }
                default:
                    SetupQuestion(title: "What do you\nwant next?", note: "Save for it, and it gets built part by part.") {
                        GoalForm(draft: $draft, fill: .white)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Button(step == 3 ? "Start this kit" : "Next", action: goOn).buttonStyle(.big).disabled(!isAnswered)
                if step == 3 { Button("Skip for now", action: skip).buttonStyle(.link) }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(.ground)
        }
        .sensoryFeedback(.selection, trigger: step)
    }

    private var isAnswered: Bool {
        switch step {
        case 1: balance(account) != nil
        case 2: paise(month) != nil
        default: draft.goal != nil
        }
    }

    private func goOn() {
        if step < 3 { step += 1 } else { finish(with: draft.goal) }
    }

    private func skip() { finish(with: nil) }

    private func finish(with goal: Goal?) {
        store.change { ledger in
            ledger.balance = balance(account) ?? 0
            ledger.budget = paise(month) ?? 0
            ledger.checked = .now
            ledger.started = .now
            if let goal { ledger.goals = [goal] }
        }
    }
}
