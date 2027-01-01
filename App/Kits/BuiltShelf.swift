import SwiftUI

/// Finished kits that were bought.
struct BuiltShelf: View {
    let goals: [Goal]
    @Binding var panel: Panel?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Heading(text: "Built", size: 20)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: 3), spacing: 14) {
                ForEach(goals) { goal in
                    Button { panel = .goal(goal) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            KitPicture(art: KitShelf.shared.art(goal.kit))
                                .padding(12)
                                .frame(height: 96)
                                .background(.edge, in: .rect(cornerRadius: 16))
                            Text(goal.name).font(.text(15, .bold)).lineLimit(2)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
