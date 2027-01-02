import Foundation
import ImageIO
import Vision

/// Reads the text on a screenshot, on the phone itself.
enum ScreenReader {
    static func lines(in image: Data) async throws -> [ScreenLine] {
        guard let source = CGImageSourceCreateWithData(image as CFData, nil),
              let picture = CGImageSourceCreateImageAtIndex(source, 0, nil) else { throw CocoaError(.fileReadCorruptFile) }
        // One after the other, because several at once can get stuck on a phone.
        var english = try await read(picture, languages: ["en-IN"]), page = picture
        // Only Fave's pages need this, and they always offer to split.
        if english.contains(where: { $0.text.lowercased().contains("split") }), let plain = FavePage(picture)?.plain(beside: english) {
            page = plain
            english = try await read(page, languages: ["en-IN"])
        }
        // Where the Hindi reading is missing, Kit asks for the amount.
        let hindi = (try? await read(page, languages: ["hi-IN", "en-IN"])) ?? []
        var lines = ScreenLine.merged(english: english, hindi: hindi).sorted { $0.box.minY > $1.box.minY }
        for index in lines.indices where lines[index].text.contains("₹") { lines[index].isGreen = isGreen(lines[index].box, on: picture) }
        return lines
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

    private static func isGreen(_ box: CGRect, on picture: CGImage) -> Bool {
        let size = CGSize(width: picture.width, height: picture.height)
        // Text boxes count from the bottom, pictures from the top.
        let area = CGRect(x: box.minX * size.width, y: (1 - box.maxY) * size.height, width: box.width * size.width, height: box.height * size.height).integral
        guard let writing = picture.cropping(to: area) else { return false }
        let width = writing.width, height = writing.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            context?.draw(writing, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        let greens = stride(from: 0, to: bytes.count, by: 4).count { Int(bytes[$0 + 1]) > Int(bytes[$0]) + 40 && bytes[$0 + 1] >= bytes[$0 + 2] }
        return greens > width * height / 20
    }
}
