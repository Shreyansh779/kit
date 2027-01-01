import SwiftUI

/// What the goal being typed will be built as.
struct KitPreview: View {
    let draft: GoalDraft
    let fill: Color
    let change: () -> Void

    var body: some View {
        let drawing = draft.drawing
        let art = KitShelf.shared.art(drawing ?? "piggy bank")
        HStack(spacing: 14) {
            KitPicture(art: art)
                .id(art.kit.id)
                .transition(.scale(0.8).combined(with: .opacity))
                .padding(10)
                .frame(width: 96, height: 96)
                .background(.ground, in: .rect(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 2) {
                if draft.name.isEmpty, drawing == nil {
                    Text("Type what you want").font(.text(17, .bold))
                    Text("Kit draws it and splits it into ten parts.").font(.text(15)).foregroundStyle(.quietInk)
                } else {
                    Text(drawing == nil ? "I don’t know this one" : art.kit.name).font(.text(17, .bold))
                    Text(drawing == nil ? "Pick the kit that looks closest." : parts).font(.text(15)).foregroundStyle(.quietInk)
                    Button(drawing == nil ? "Pick a kit" : "Change kit", action: change).buttonStyle(.link)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(8)
        .background(fill, in: .rect(cornerRadius: 22))
        .animation(.snappy(duration: 0.3), value: art.kit.id)
    }

    private var parts: String { draft.goal.map { "Ten parts of \(rupees($0.price / 10))" } ?? "In ten parts" }
}
