import Foundation
import ImageIO
import Vision

/// Reads the text on a screenshot, on the phone itself.
enum ScreenReader {
    static func lines(in image: Data) async throws -> [ScreenLine] {
        guard let source = CGImageSourceCreateWithData(image as CFData, nil),
              let picture = CGImageSourceCreateImageAtIndex(source, 0, nil) else { throw CocoaError(.fileReadCorruptFile) }
        var lines = try await text(on: picture).sorted { $0.box.minY > $1.box.minY }
        for index in lines.indices where lines[index].text.contains("₹") {
            let box = lines[index].box, width = Double(picture.width), height = Double(picture.height)
            // Text boxes count from the bottom, pictures from the top.
            let area = CGRect(x: box.minX * width, y: (1 - box.maxY) * height, width: box.width * width, height: box.height * height).integral
            guard let writing = picture.cropping(to: area) else { continue }
            let (isGreen, arrow) = green(in: writing)
            lines[index].isGreen = isGreen
            // Fave puts an arrow behind money that came in, and it reads like one more digit: "₹70" for ₹7.
            guard let arrow else { continue }
            let amount = CGRect(x: area.minX - area.height, y: area.minY - area.height / 2, width: area.height * 0.9 + Double(arrow), height: area.height * 2)
            let again = if let cut = picture.cropping(to: amount) { try await text(on: cut) } else { [ScreenLine]() }
            lines[index].text = again.first { $0.text.contains("₹") }?.text ?? "₹?"
        }
        return lines
    }

    private static func text(on picture: CGImage) async throws -> [ScreenLine] {
        async let hindiLines = read(picture, languages: ["hi-IN", "en-IN"])
        let english = try await read(picture, languages: ["en-IN"])
        // Where the Hindi reading is missing, Kit asks for the amount.
        let hindi = (try? await hindiLines) ?? []
        return ScreenLine.merged(english: english, hindi: hindi)
    }

    private static func read(_ picture: CGImage, languages: [String]) async throws -> [ScreenLine] {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        request.recognitionLanguages = languages.map { Locale.Language(identifier: $0) }
        return try await request.perform(on: picture).compactMap { line in
            line.topCandidates(1).first.map { ScreenLine(text: $0.string, box: line.boundingBox.cgRect) }
        }
    }

    /// Whether an amount is green, and how far from its left side Fave's light green arrow begins.
    private static func green(in writing: CGImage) -> (isGreen: Bool, arrow: Int?) {
        let width = writing.width, height = writing.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            context?.draw(writing, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        var greens = 0
        var lights = [Int](repeating: 0, count: width)
        for pixel in 0..<width * height {
            let red = Int(bytes[pixel * 4]), green = Int(bytes[pixel * 4 + 1]), blue = Int(bytes[pixel * 4 + 2])
            guard green > red + 40, green >= blue else { continue }
            greens += 1
            // The soft edges of green writing never get this light and this green at once.
            if green > 200, green > red + 80 { lights[pixel % width] += 1 }
        }
        return (greens > width * height / 20, lights.firstIndex { $0 > height / 8 })
    }
}
