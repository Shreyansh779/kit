import SwiftUI

/// The ten parts in a row, hanging from a bar until they are paid for.
struct PartTiles: View {
    let art: KitArt
    let progress: KitProgress

    var body: some View {
        HStack(spacing: 5) {
            ForEach(art.parts) { part in
                PartTile(part: part, fill: part.id < progress.parts ? 1 : part.id == progress.parts ? progress.nextPart : 0)
            }
        }
        .padding(.top, 18)
        .overlay(alignment: .top) {
            RoundedRectangle(cornerRadius: 5)
                .fill(.plastic)
                .overlay(alignment: .top) { Capsule().fill(.edge).frame(height: 2).padding(.horizontal, 4) }
                .frame(height: 10)
        }
        .padding(.bottom, 5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(progress.parts) of 10 parts paid for")
    }
}
