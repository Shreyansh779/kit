import SwiftUI

struct PurposeChips: View {
    let chosen: Purpose?
    let choose: (Purpose) -> Void

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(Purpose.allCases, id: \.self) { purpose in
                Button(purpose.name) { choose(purpose) }.buttonStyle(.chip(isOn: purpose == chosen))
            }
        }
    }
}
