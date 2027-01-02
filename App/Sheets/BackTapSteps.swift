import SwiftUI

/// The last part of the double-tap: iOS has to be told which shortcut it runs.
struct BackTapSteps: View {
    /// The shortcut's name in the list.
    let name: String
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Then link it to the double-tap").font(.text(20, .heavy)).accessibilityAddTraits(.isHeader)
            StepList(steps: [
                "Open the Settings app. Go to *Accessibility*, *Touch*, *Back Tap*, *Double Tap*.",
                "Near the bottom, pick *\(name)*.",
            ])
            Button("Open Settings", action: openSettings).buttonStyle(.big).padding(.top, 8)
        }
        .padding(.top, 30)
    }

    private func openSettings() {
        if let url = URL(string: "App-prefs:ACCESSIBILITY&path=TOUCH_REACHABILITY_TITLE/Back%20Tap") { openURL(url) }
    }
}
