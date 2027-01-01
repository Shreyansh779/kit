import SwiftUI

/// A white sheet that is as tall as what is in it, and scrolls when that doesn't fit.
struct PanelSheet<Content: View>: View {
    @Environment(Store.self) private var store
    @ViewBuilder let content: Content
    @State private var height = 400.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content
                if let trouble = store.trouble { Text(trouble).font(.text(16, .semibold)).padding(.top, 12) }
            }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 12)
                .onGeometryChange(for: Double.self) { $0.size.height } action: { height = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .font(.text(17))
        .foregroundStyle(.ink)
        .tint(.ink)
        .monospacedDigit()
        .presentationDetents([.height(height)])
        .presentationCornerRadius(34)
        .presentationBackground(.white)
    }
}
