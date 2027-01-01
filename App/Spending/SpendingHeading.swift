import SwiftUI

struct SpendingHeading: View {
    let most: Spending
    let total: Int
    let block: Int
    /// Whether a block is the price of one part of the kit on Home.
    let isPart: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Heading(text: "\(most.purpose.name) \(verb)\n\(cost)", size: 34)
            Text("\(rupees(total)) spent this month. Each full block is \(rupees(block))\(isPart ? ", the price of one part" : "").")
                .foregroundStyle(.softInk)
        }
    }

    /// "Shopping cost you" is too wide for one line.
    private var verb: String { most.purpose == .shopping ? "took" : "cost you" }

    private var cost: String {
        guard isPart else { return rupees(most.total) }
        let parts = (most.total + block / 2) / block
        return "\(inWords(parts)) \(parts == 1 ? "part" : "parts")"
    }
}
