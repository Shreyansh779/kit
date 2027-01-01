import SwiftUI

/// Moulded blocks in a row. A full one stands for the same money in every row.
struct BlockBar: Shape {
    let amount: Int
    /// The longest row, which sets how wide a block can be.
    let biggest: Int
    let block: Int

    nonisolated func path(in rect: CGRect) -> Path {
        let gap = 3.0
        let most = max(1, Double(biggest) / Double(block))
        let unit = min(100, (rect.width - gap * most.rounded(.up)) / most)
        var path = Path()
        var x = rect.minX
        for start in stride(from: 0, to: amount, by: block) {
            let width = max(5, unit * min(1, Double(amount - start) / Double(block)))
            let corner = min(7, width / 2)
            path.addRoundedRect(in: CGRect(x: x, y: rect.minY, width: width, height: rect.height), cornerSize: CGSize(width: corner, height: corner))
            x += width + gap
        }
        return path
    }
}
