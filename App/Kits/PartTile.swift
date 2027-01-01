import SwiftUI

struct PartTile: View {
    let part: KitArt.Part
    /// How much of it is paid for, 0 to 1.
    let fill: Double

    var body: some View {
        Rectangle()
            .fill(.plastic)
            .overlay { Rectangle().fill(.white).scaleEffect(y: fill, anchor: .bottom) }
            .overlay { FittedPath(drawing: part.silhouette, box: part.plan.box).fill(fill >= 1 ? .ink : .edge).padding(5) }
            .clipShape(.rect(cornerRadius: 8))
            .background(alignment: .top) { Rectangle().fill(.plastic).frame(width: 5, height: 12).offset(y: -10).opacity(fill >= 1 ? 0 : 1) }
            .frame(height: 46)
            .offset(y: fill >= 1 ? 5 : 0)
            .animation(.easeOut(duration: 0.4), value: fill)
    }
}
