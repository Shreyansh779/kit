import SwiftUI

struct TemptedCard: View {
    @Binding var panel: Panel?

    var body: some View {
        HStack(spacing: 12) {
            Text("Tempted to buy something? See what it really costs").font(.text(16, .semibold)).frame(maxWidth: .infinity, alignment: .leading)
            Button("Check it") { panel = .tempted }.buttonStyle(.orange)
        }
        .padding(10)
        .padding(.leading, 10)
        .background(.white, in: .rect(cornerRadius: 20))
    }
}
