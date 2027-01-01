import Foundation
import Vision

/// Reads the text on a screenshot, on the phone itself.
enum ScreenReader {
    static func lines(in image: Data) async throws -> [ScreenLine] {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        return try await request.perform(on: image)
            .sorted { $0.boundingBox.origin.y > $1.boundingBox.origin.y }
            .compactMap { line in
                line.topCandidates(1).first.map { ScreenLine(text: $0.string, height: line.boundingBox.height) }
            }
    }
}
