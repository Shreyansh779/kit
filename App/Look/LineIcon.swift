import SwiftUI

/// The three icons in the bar at the bottom, drawn on a 24 by 24 grid.
struct LineIcon: Shape {
    static let home = LineIcon(path: "M 4 11 L 12 4 L 20 11 M 6 9.500 L 6 20 L 18 20 L 18 9.500 M 12 20 L 12 15")
    static let spending = LineIcon(path: "M 4 6 L 20 6 M 4 12 L 14 12 M 4 18 L 10 18")
    static let kits = LineIcon(path: "M 3 5 L 21 5 M 6 5 L 6 9 M 12 5 L 12 9 M 18 5 L 18 9 M 4.500 9 L 7.500 9 L 7.500 19 L 4.500 19 Z M 10.500 9 L 13.500 9 L 13.500 16 L 10.500 16 Z M 16.500 9 L 19.500 9 L 19.500 19 L 16.500 19 Z")

    let path: String

    nonisolated func path(in rect: CGRect) -> Path {
        Path(svg: path)
            .applying(CGAffineTransform(scaleX: rect.width / 24, y: rect.height / 24))
            .strokedPath(StrokeStyle(lineWidth: 2.2 * rect.width / 24, lineCap: .round, lineJoin: .round))
    }
}
