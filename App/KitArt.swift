import SwiftUI

/// A kit with its drawings turned into paths.
struct KitArt: Sendable {
    struct Paint: Sendable {
        let path: Path
        let line: Double?
        let color: Color

        func draw(in context: GraphicsContext) {
            if let line {
                context.stroke(path, with: .color(color), style: .tube(line))
            } else {
                context.fill(path, with: .color(color))
            }
        }
    }

    struct Part: Sendable, Identifiable {
        /// Its place in the order they get paid for, from 0.
        let id: Int
        let plan: Kit.Part
        /// The part itself, then its details.
        let paints: [Paint]
        /// The whole part as one filled shape.
        let silhouette: Path
    }

    let kit: Kit
    let parts: [Part]
    let backToFront: [Part]

    init(_ kit: Kit) {
        self.kit = kit
        parts = kit.parts.enumerated().map { index, plan in
            let paints = plan.shapes.map { Paint(path: Path(svg: $0.d), line: $0.line, color: $0.tone.color) }
            return Part(id: index, plan: plan, paints: paints, silhouette: paints[0].line.map { paints[0].path.strokedPath(.tube($0)) } ?? paints[0].path)
        }
        backToFront = parts.sorted { $0.plan.depth < $1.plan.depth }
    }
}

extension StrokeStyle {
    static func tube(_ width: Double) -> StrokeStyle { StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round) }
}

private extension Kit.Tone {
    var color: Color {
        switch self {
        case .white: .white
        case .ink: .ink
        case .shade: .shade
        }
    }
}
