import SwiftUI

extension CGAffineTransform {
    /// Makes a box as large as fits, in the middle of another.
    static func fitting(_ box: CGRect, in space: CGRect) -> CGAffineTransform {
        let scale = min(space.width / max(box.width, 1), space.height / max(box.height, 1))
        return CGAffineTransform(translationX: space.midX, y: space.midY).scaledBy(x: scale, y: scale).translatedBy(x: -box.midX, y: -box.midY)
    }
}

/// A drawing as large as fits.
struct FittedPath: Shape {
    let drawing: Path
    let box: CGRect

    nonisolated func path(in rect: CGRect) -> Path { drawing.applying(.fitting(box, in: rect)) }
}
