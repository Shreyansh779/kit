import SwiftUI

/// Shown when a reminder can't be set because notifications are off for the app.
struct NotificationsOff: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Notifications are off for Kit, so it can’t remind you.").font(.text(16)).foregroundStyle(.quietInk)
            Button("Open Settings", action: openSettings).buttonStyle(.link)
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
    }
}
