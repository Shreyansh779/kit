import SwiftUI

struct HomeView: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?

    var body: some View {
        let goal = store.ledger.currentGoal
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
                    Text(goal.map { "\($0.name) kit" } ?? "Kit").font(.text(17, .bold)).lineLimit(1)
                    Spacer()
                    Button("Add a payment by hand", systemImage: "plus", action: addPayment).buttonStyle(.square)
                    Button("Settings", systemImage: "slider.horizontal.3") { panel = .settings }.buttonStyle(.square)
                }
                if let goal {
                    HomeKit(goal: goal, panel: $panel).id(goal.id)
                } else {
                    Heading(text: "What do you\nwant next?").padding(.top, 40)
                    Text("Pick something to save for. Kit builds it part by part as you save.").foregroundStyle(.softInk).padding(.top, 6)
                    Button("Start a kit") { panel = .goal(nil) }.buttonStyle(.big).padding(.top, 16)
                }
                AccountRow(panel: $panel).padding(.top, 18)
                SetupCard(panel: $panel).padding(.top, 14)
                TodayList(panel: $panel).padding(.top, 26)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
        }
        .scrollIndicators(.hidden)
        .contentMargins(.bottom, 84, for: .scrollContent)
        #if DEBUG
        .defaultScrollAnchor(Demo.screen == "question" ? .bottom : nil)
        #endif
    }

    private func addPayment() {
        panel = .entry(Entry(kind: .paid, amount: 0, date: .now), isNew: true)
    }
}
