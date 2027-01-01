import SwiftUI

struct PurposeChips: View {
    @Environment(\.dynamicTypeSize) private var textSize
    let chosen: Purpose?
    let choose: (Purpose) -> Void

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: textSize.isAccessibilitySize ? 2 : 3), spacing: 8) {
            ForEach(Purpose.allCases, id: \.self) { purpose in
                Button(purpose.name) { choose(purpose) }.buttonStyle(.chip(isOn: purpose == chosen))
            }
        }
    }
}
