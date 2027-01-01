import SwiftUI

struct Heading: View {
    let text: String
    var size = 29.0

    var body: some View {
        Text(text)
            .font(.display(size))
            .tracking(size * -0.03)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}
