import SwiftUI

struct GoalForm: View {
    @Binding var draft: GoalDraft
    /// Peach on a white sheet, white on the orange page.
    var fill: Color = .peach
    @State private var isChoosing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            KitPreview(draft: draft, fill: fill) { isChoosing = true }
            WordField(label: "What do you want?", example: "Headphones", text: $draft.name, fill: fill)
            if draft.name.isEmpty { KitIdeas(name: $draft.name, fill: fill) }
            Text("What does it cost?").font(.text(17, .bold)).padding(.top, 8).accessibilityHidden(true)
            AmountField(label: "What does it cost?", text: $draft.price, fill: fill)
        }
        .sheet(isPresented: $isChoosing) { KitChooser(kit: $draft.kit) }
    }
}
