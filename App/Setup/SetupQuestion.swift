import SwiftUI

struct SetupQuestion<Answer: View>: View {
    let title: String
    let note: String
    @ViewBuilder let answer: Answer

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Heading(text: title)
            Text(note).foregroundStyle(.softInk).padding(.bottom, 10)
            answer
        }
    }
}
