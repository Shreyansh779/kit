import SwiftUI

struct SenderChips: View {
    private static let senders = ["Friend", "Family", "Work", "Refund"]

    @Environment(\.dynamicTypeSize) private var textSize
    let chosen: String?
    let choose: (String) -> Void

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: textSize.isAccessibilitySize ? 2 : 4), spacing: 8) {
            ForEach(Self.senders, id: \.self) { sender in
                Button(sender) { choose(sender) }.buttonStyle(.chip(isOn: sender == chosen))
            }
        }
    }
}
