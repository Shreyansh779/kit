import SwiftUI

/// A kit in its frame at one moment. What it shows follows from three numbers, so moving those animates it.
struct KitDrawing: View, Animatable {
    let art: KitArt
    /// Parts from here on stay on the frame.
    let reach: Int
    /// Parts paid for, with the next one counted by how much of it is paid.
    var paid: Double
    /// Parts that have gone from the frame to the kit.
    var landed: Double
    /// 1 once the finished kit fills the frame.
    var grown: Double

    nonisolated var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(paid, AnimatablePair(landed, grown)) }
        set { (paid, landed, grown) = (newValue.first, newValue.second.first, newValue.second.second) }
    }

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 342, y: size.width / 342)
            drawFrame(in: context)
            for part in art.parts { drawGhost(of: part, in: context) }
            for part in art.backToFront { draw(part, in: context) }
            markNext(in: context)
        }
        .aspectRatio(342 / 292, contentMode: .fit)
    }

    /// 0 on the frame, 1 on the kit. The last part may go a little too far and settle.
    private func flight(_ part: KitArt.Part) -> Double {
        guard part.id < reach else { return 0 }
        let way = max(0, landed - Double(part.id))
        return part.id == reach - 1 ? way : min(1, way)
    }

    private func fill(_ part: KitArt.Part) -> Double { min(1, max(0, paid - Double(part.id))) }

    /// How much of the plastic look is left: it goes as soon as a part comes off.
    private func plastic(_ part: KitArt.Part) -> Double { max(0, 1 - flight(part) * 3) }

    private func drawFrame(in context: GraphicsContext) {
        for part in art.parts {
            context.stroke(Path { $0.addLines(part.plan.stub) }, with: .color(.plastic), lineWidth: 6)
            context.stroke(Path { $0.addLines(part.plan.runner) }, with: .color(.plastic.opacity(plastic(part))), lineWidth: 6)
        }
        context.stroke(Path(roundedRect: CGRect(x: 8, y: 8, width: 326, height: 276), cornerRadius: 22), with: .color(.plastic), lineWidth: 11)
        context.stroke(Path(roundedRect: CGRect(x: 6, y: 6, width: 330, height: 280), cornerRadius: 24), with: .color(.edge), lineWidth: 2)
    }

    /// A dashed outline where the part will go. The next one is darker.
    private func drawGhost(of part: KitArt.Part, in context: GraphicsContext) {
        let isNext = part.id == Int(paid + 0.0001)
        context.stroke(outline(part), with: .color((isNext ? Color.ink : .plastic).opacity(plastic(part))), style: .dashed(isNext ? 2 : 1.5))
    }

    /// Shows the next part's place on top of the parts that would otherwise hide it.
    private func markNext(in context: GraphicsContext) {
        guard let next = art.parts.first(where: { $0.id == Int(paid + 0.0001) }), plastic(next) == 1 else { return }
        for part in art.parts where flight(part) >= 1 {
            var onPart = context
            onPart.clip(to: part.silhouette.applying(art.kit.home.transform))
            onPart.stroke(outline(next), with: .color(.plastic), style: .dashed(2))
        }
    }

    private func outline(_ part: KitArt.Part) -> Path { part.paints[0].path.applying(art.kit.home.transform) }

    private func draw(_ part: KitArt.Part, in context: GraphicsContext) {
        let place = part.plan.slot.toward(art.kit.home, flight(part)).toward(art.kit.done, grown)
        var local = context
        local.concatenate(place.transform)
        let fill = fill(part), paint = part.paints[0]

        if plastic(part) > 0, fill < 1 || flight(part) > 0 {
            var loose = local
            loose.opacity = plastic(part)
            if let line = paint.line {
                loose.stroke(paint.path, with: .color(.edge), style: .tube(line))
                loose.stroke(paint.path, with: .color(.plastic), style: .tube(max(line * 0.66, line - 2.6 / place.scale)))
            } else {
                loose.fill(paint.path, with: .color(.plastic))
                loose.stroke(paint.path, with: .color(.edge), style: .tube(1.5 / place.scale))
            }
        }
        if fill > 0 {
            let box = part.plan.box.insetBy(dx: -2, dy: -2)
            if fill < 1 { local.clip(to: Path(CGRect(x: box.minX, y: box.maxY - box.height * fill, width: box.width, height: box.height * fill))) }
            for paint in part.paints { paint.draw(in: local) }
        }
    }
}

private extension Kit.Place {
    var transform: CGAffineTransform { CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: at.x, ty: at.y) }

    /// Part of the way to another place.
    func toward(_ other: Kit.Place, _ way: Double) -> Kit.Place {
        Kit.Place(at: CGPoint(x: at.x + (other.at.x - at.x) * way, y: at.y + (other.at.y - at.y) * way), scale: scale + (other.scale - scale) * way)
    }
}

private extension StrokeStyle {
    static func dashed(_ width: Double) -> StrokeStyle { StrokeStyle(lineWidth: width, lineCap: .round, dash: [5, 5]) }
}
