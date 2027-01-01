import SwiftUI

/// One kind of spending as a row of blocks. Tapping shows the shops.
struct SpendingRow: View {
    let spending: Spending
    let biggest: Int
    let block: Int
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 0) {
            Button(action: toggle) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(spending.purpose.name).font(.text(18, .bold))
                        Spacer()
                        Text(rupees(spending.total)).font(.text(19, .heavy))
                        Image(systemName: "chevron.down").font(.system(size: 13, weight: .heavy)).rotationEffect(.degrees(isOpen ? 180 : 0)).accessibilityHidden(true)
                    }
                    BlockBar(amount: spending.total, biggest: biggest, block: block).frame(height: 28)
                }
                .padding(.vertical, 6)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint(isOpen ? "Hides the shops" : "Shows the shops")
            if isOpen {
                VStack(spacing: 0) {
                    ForEach(spending.shops) { shop in
                        HStack {
                            Text(shop.times > 1 ? "\(shop.name), \(shop.times) times" : shop.name)
                            Spacer()
                            Text(rupees(shop.total)).font(.text(16, .bold))
                        }
                        .frame(minHeight: 44)
                        .accessibilityElement(children: .combine)
                    }
                }
                .font(.text(16))
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
                .background(.white, in: .rect(cornerRadius: 16))
                .padding(.bottom, 8)
                .transition(.opacity)
            }
        }
    }

    private func toggle() {
        withAnimation(.smooth(duration: 0.25)) { isOpen.toggle() }
    }
}
