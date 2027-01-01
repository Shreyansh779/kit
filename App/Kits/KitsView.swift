import SwiftUI

struct KitsView: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?

    var body: some View {
        let building = store.ledger.goals.filter { store.ledger.purchase(of: $0) == nil }
        let built = store.ledger.goals.filter { store.ledger.purchase(of: $0) != nil }
        let left = store.ledger.leftToday(now: store.now)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Heading(text: title(building.count, built: built.count), size: 34)
                    Spacer()
                    Button("Start a kit", systemImage: "plus") { panel = .goal(nil) }.buttonStyle(.square)
                }
                Text(left < 100 ? "Nothing left today. More tomorrow." : "\(rupees(left)) left today. Move some here?").foregroundStyle(.softInk).padding(.top, 6)
                ForEach(building) { KitRow(goal: $0, panel: $panel).padding(.top, 22) }
                if !built.isEmpty { BuiltShelf(goals: built, panel: $panel).padding(.top, 30) }
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
        }
        .scrollIndicators(.hidden)
        .contentMargins(.bottom, 84, for: .scrollContent)
    }

    private func title(_ count: Int, built: Int) -> String {
        guard count > 0 else { return built > 0 ? "What’s next?" : "No kits yet" }
        return "\(inWords(count).capitalized) \(count == 1 ? "kit" : "kits")"
    }
}
