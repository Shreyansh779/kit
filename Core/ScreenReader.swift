import Foundation
import Vision

/// Reads the text on a screenshot, on the phone itself.
enum ScreenReader {
    static func lines(in image: Data) async throws -> [ScreenLine] {
        async let hindiLines = read(image, languages: ["hi-IN", "en-IN"])
        let english = try await read(image, languages: ["en-IN"])
        // Where the Hindi reading is missing, Kit asks for the amount.
        let hindi = (try? await hindiLines) ?? []
        return ScreenLine.merged(english: english, hindi: hindi).sorted { $0.box.minY > $1.box.minY }
    }

    private static func read(_ image: Data, languages: [String]) async throws -> [ScreenLine] {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        request.recognitionLanguages = languages.map { Locale.Language(identifier: $0) }
        return try await request.perform(on: image).compactMap { line in
            line.topCandidates(1).first.map { ScreenLine(text: $0.string, box: line.boundingBox.cgRect) }
        }
    }
}
