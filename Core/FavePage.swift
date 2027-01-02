import CoreGraphics
import CoreText
import Foundation

/// A screenshot of Fave, whose amounts Apple's reader gets wrong: it takes the small rupee sign for a digit or a dot,
/// and the arrow behind money that came in for one more digit. So a plain sign goes over Fave's own, and the arrow goes away.
struct FavePage {
    private let context: CGContext
    private let bytes: UnsafeMutablePointer<UInt8>
    private let width: Int
    private let height: Int

    init?(_ picture: CGImage) {
        (width, height) = (picture.width, picture.height)
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue),
              let bytes = context.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
        context.draw(picture, in: CGRect(x: 0, y: 0, width: width, height: height))
        (self.context, self.bytes) = (context, bytes)
    }

    /// The same page with a plain amount, looked for beside each of the lines. Nil when there is nothing to change.
    func plain(beside lines: [ScreenLine]) -> CGImage? {
        lines.contains { makePlain($0.box) } ? context.makeImage() : nil
    }

    private func makePlain(_ box: CGRect) -> Bool {
        var shapes = findShapes(in: rows(of: box))
        let hasArrow = shapes.last.map(isArrow) ?? false
        if hasArrow { cover(shapes.removeLast()) }

        // Digits are as tall as the last one. Commas and dots are much smaller, and the sign is in between.
        guard let last = shapes.last,
              let at = shapes.lastIndex(where: { (0.5...0.85).contains($0.height / last.height) && abs($0.maxY - last.maxY) < last.height / 8 }),
              at < shapes.count - 1 else { return hasArrow }
        let sign = shapes[at], next = shapes[at + 1], before = at > 0 ? shapes[at - 1].maxX : 0
        // It stands close to a digit. Farther from anything else, or it's a small letter in a word.
        guard next.height > last.height * 0.85, next.minX - sign.maxX < last.height / 4, sign.minX - before > last.height / 2,
              // As tall as the digits, which are 0.7 of their font's size.
              let font = CTFontCreateUIFontForLanguage(.emphasizedSystem, last.height / 0.7, nil) else { return hasArrow }

        cover(sign)
        darken(CGRect(x: sign.maxX, y: last.minY, width: last.maxX - sign.maxX, height: last.height).insetBy(dx: -2, dy: -last.height / 4))
        let plain = CTLineCreateWithAttributedString(NSAttributedString(string: "₹", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]))
        context.textPosition = CGPoint(x: sign.maxX - CGFloat(CTLineGetTypographicBounds(plain, nil, nil, nil)), y: CGFloat(height) - last.maxY)
        CTLineDraw(plain, context)
        return true
    }

    /// The rows of pixels with this line of text and what stands beside it, up to the empty ones above and below.
    private func rows(of box: CGRect) -> Range<Int> {
        // Text boxes count from the bottom, pixels from the top. The amount is taller than the name beside it.
        let middle = Int((1 - box.midY) * CGFloat(height)), most = Int(box.height * CGFloat(height))
        let above = (middle - most..<middle).clamped(to: 0..<height), below = (middle..<middle + most).clamped(to: 0..<height)
        func isEmpty(_ y: Int) -> Bool { !columns.contains { darkest($0, y) < 150 } }
        return (above.last(where: isEmpty) ?? above.lowerBound)..<(below.first(where: isEmpty) ?? below.upperBound)
    }

    /// Not up to the right edge, where a scroll bar can be.
    private var columns: Range<Int> { 0..<width * 97 / 100 }

    /// Letters, digits and pictures on some rows of pixels, from left to right. A gap ends one.
    private func findShapes(in rows: Range<Int>) -> [CGRect] {
        var shapes: [CGRect] = []
        for x in columns {
            guard let first = rows.first(where: { darkest(x, $0) < 150 }), let last = rows.last(where: { darkest(x, $0) < 150 }) else { continue }
            let column = CGRect(x: x, y: first, width: 1, height: last - first + 1)
            if let shape = shapes.last, shape.maxX == column.minX { shapes[shapes.count - 1] = shape.union(column) } else { shapes.append(column) }
        }
        return shapes
    }

    /// The least of a pixel's three colors, so that colored writing is as dark as black.
    private func darkest(_ x: Int, _ y: Int) -> UInt8 {
        let pixel = bytes + (y * width + x) * 4
        return min(pixel[0], pixel[1], pixel[2])
    }

    /// Nothing else is this light and this green at once.
    private func isArrow(_ shape: CGRect) -> Bool {
        var lights = 0
        for y in Int(shape.minY)..<Int(shape.maxY) {
            for x in Int(shape.minX)..<Int(shape.maxX) {
                let pixel = bytes + (y * width + x) * 4
                if pixel[1] > 200, Int(pixel[1]) > Int(pixel[0]) + 80 { lights += 1 }
            }
        }
        return CGFloat(lights) > shape.width * shape.height * 0.3
    }

    /// Paints over a shape with the color at its corner, which is what lies behind it.
    private func cover(_ shape: CGRect) {
        let area = shape.insetBy(dx: -2, dy: -2).intersection(CGRect(x: 0, y: 0, width: width, height: height))
        let pixel = bytes + (Int(area.minY) * width + Int(area.minX)) * 4
        context.setFillColor(red: CGFloat(pixel[0]) / 255, green: CGFloat(pixel[1]) / 255, blue: CGFloat(pixel[2]) / 255, alpha: 1)
        context.fill(CGRect(x: area.minX, y: CGFloat(height) - area.maxY, width: area.width, height: area.height))
    }

    /// Turns colored writing black, like the amounts that went out.
    private func darken(_ area: CGRect) {
        let area = area.intersection(CGRect(x: 0, y: 0, width: width, height: height))
        for y in Int(area.minY)..<Int(area.maxY) {
            for x in Int(area.minX)..<Int(area.maxX) {
                let pixel = bytes + (y * width + x) * 4, dark = darkest(x, y)
                (pixel[0], pixel[1], pixel[2]) = (dark, dark, dark)
            }
        }
    }
}
