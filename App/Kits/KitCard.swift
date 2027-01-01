import SwiftUI

struct KitCard: View {
    let kit: Kit
    var isChosen = false

    var body: some View {
        VStack(spacing: 6) {
            KitPicture(art: KitShelf.shared.art(kit.id))
                .padding(12)
                .frame(maxWidth: .infinity)
                .frame(height: 104)
                .background(.ground, in: .rect(cornerRadius: 18))
                .overlay { if isChosen { RoundedRectangle(cornerRadius: 18).strokeBorder(.ink, lineWidth: 3) } }
            Text(kit.name).font(.text(14, .bold)).lineLimit(2).multilineTextAlignment(.center)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}
