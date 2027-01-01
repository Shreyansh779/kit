import SwiftUI

/// A big rupee amount to type in.
struct AmountField: View {
    let label: String
    @Binding var text: String
    var fill: Color = .peach
    /// Opens the keyboard straight away.
    var isFirst = false
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text("₹").accessibilityHidden(true)
            TextField(label, text: $text, prompt: Text("0").foregroundStyle(.quietInk.opacity(0.5)))
                // A text field with an example in it doesn't pass its title on to VoiceOver.
                .accessibilityLabel(label)
                .keyboardType(.decimalPad)
                .focused($isFocused)
        }
        .font(.display(24))
        .padding(.horizontal, 18)
        .frame(minHeight: 60)
        .background(fill, in: .rect(cornerRadius: 18))
        .onAppear { isFocused = isFirst }
    }
}

struct WordField: View {
    let label: String
    let example: String
    @Binding var text: String
    var fill: Color = .peach

    var body: some View {
        TextField(label, text: $text, prompt: Text(example).foregroundStyle(.quietInk.opacity(0.7)))
            .accessibilityLabel(label)
            .font(.text(19, .bold))
            .submitLabel(.done)
            .padding(.horizontal, 18)
            .frame(minHeight: 60)
            .background(fill, in: .rect(cornerRadius: 18))
    }
}
