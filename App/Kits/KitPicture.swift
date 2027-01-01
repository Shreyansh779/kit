import SwiftUI

/// The finished thing on its own. Its white parts need an orange background.
struct KitPicture: View {
    let art: KitArt

    var body: some View {
        Canvas { context, size in
            let box = art.kit.box
            context.concatenate(.fitting(box, in: CGRect(origin: .zero, size: size)))
            for part in art.backToFront {
                for paint in part.paints { paint.draw(in: context) }
            }
        }
        .accessibilityHidden(true)
    }
}
