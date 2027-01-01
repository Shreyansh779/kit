import SwiftUI

extension Path {
    /// Reads a drawing from kits.json: absolute M, L, C, Q and Z, with a space between everything.
    nonisolated init(svg: String) {
        self.init()
        var command = "M"
        var points: [CGPoint] = []
        var x: Double?
        for token in svg.split(separator: " ") {
            guard let number = Double(token) else {
                command = String(token)
                if command == "Z" { closeSubpath() }
                continue
            }
            guard let first = x else { x = number; continue }
            points.append(CGPoint(x: first, y: number))
            x = nil
            switch (command, points.count) {
            case ("M", 1): move(to: points[0])
            case ("L", 1): addLine(to: points[0])
            case ("Q", 2): addQuadCurve(to: points[1], control: points[0])
            case ("C", 3): addCurve(to: points[2], control1: points[0], control2: points[1])
            default: continue
            }
            points = []
        }
    }
}
