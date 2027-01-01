import SwiftUI

struct SenderChips: View {
    private static let senders = ["Friend", "Family", "Work", "Refund"]

    let chosen: String?
    let choose: (String) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Self.senders, id: \.self) { sender in
                Button(sender) { choose(sender) }.buttonStyle(.chip(isOn: sender == chosen))
            }
        }
    }
}
