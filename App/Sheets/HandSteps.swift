import SwiftUI

/// How to make a shortcut without the signing service: Shortcuts opens a blank one, and these taps fill it in.
struct HandSteps: View {
    let guide: Shortcut
    @Environment(\.openURL) private var openURL
    /// The second time, Shortcuts only comes back to the front.
    @State private var hasOpened = false
    private let apps = UPIApp.installed

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StepList(steps: guide.handSteps(for: apps))
            Button(hasOpened ? "Back to Shortcuts" : "Open a blank one", action: openShortcuts).buttonStyle(.big).padding(.top, 22)
            Text("Search finds nothing? It can take a few minutes after you install Kit.").foregroundStyle(.quietInk).padding(.top, 14)
        }
    }

    private func openShortcuts() {
        guard let url = URL(string: hasOpened ? "shortcuts://" : guide.blankPage) else { return }
        hasOpened = true
        openURL(url)
    }
}
