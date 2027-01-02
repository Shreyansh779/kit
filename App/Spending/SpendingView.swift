import SwiftUI

struct SpendingView: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?

    var body: some View {
        let spending = store.ledger.spending(now: store.now)
        let tip = store.ledger.tip(now: store.now)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let most = spending.first {
                    let part = store.ledger.currentGoal.map { $0.price / 10 }
                    let block = Spending.block(part: part, biggest: most.total)
                    SpendingHeading(most: most, total: spending.reduce(0) { $0 + $1.total }, block: block, isPart: block == part)
                        .padding(.bottom, 12)
                    ForEach(spending) { SpendingRow(spending: $0, biggest: most.total, block: block) }
                } else {
                    Heading(text: "Nothing spent\nthis month", size: 34)
                    Text("Your payments will stack up here, biggest first.").foregroundStyle(.softInk).padding(.top, 10)
                }
                if let tip { TipCard(tip: tip).padding(.top, 12) }
                TemptedCard(panel: $panel).padding(.top, 14)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 18)
        }
        .scrollIndicators(.hidden)
        .contentMargins(.bottom, 84, for: .scrollContent)
    }
}
