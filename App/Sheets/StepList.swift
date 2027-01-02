import SwiftUI

/// Numbered steps. Words between stars come out heavier, because those are the ones to tap.
struct StepList: View {
    let steps: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)").font(.text(17, .heavy)).frame(minWidth: 20, alignment: .leading)
                    Text(marked(step))
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func marked(_ step: String) -> AttributedString {
        step.split(separator: "*", omittingEmptySubsequences: false).enumerated().reduce(into: AttributedString()) { text, part in
            var piece = AttributedString(part.element)
            if !part.offset.isMultiple(of: 2) { piece.font = .text(17, .heavy) }
            text += piece
        }
    }
}
