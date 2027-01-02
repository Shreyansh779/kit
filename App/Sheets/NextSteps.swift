import SwiftUI

/// What is left to do in another app, once the shortcut is there.
struct NextSteps: View {
    let title: String
    let steps: [String]
    let button: String
    let link: String
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.text(20, .heavy)).accessibilityAddTraits(.isHeader)
            StepList(steps: steps)
            Button(button, action: open).buttonStyle(.big).padding(.top, 8)
        }
        .padding(.top, 30)
    }

    private func open() {
        if let url = URL(string: link) { openURL(url) }
    }
}

extension NextSteps {
    /// iOS has to be told which shortcut the double-tap runs, by its name in the list.
    static func backTap(_ name: String) -> NextSteps {
        NextSteps(
            title: "Then link it to the double-tap",
            steps: ["Open the Settings app. Go to *Accessibility*, *Touch*, *Back Tap*, *Double Tap*.", "Near the bottom, pick *\(name)*."],
            button: "Open Settings",
            link: "App-prefs:ACCESSIBILITY&path=TOUCH_REACHABILITY_TITLE/Back%20Tap"
        )
    }

    /// iOS adds automations switched off.
    static func switchOn(_ name: String) -> NextSteps {
        NextSteps(
            title: "Then switch it on",
            steps: ["Open the list of automations. Turn on the one that says *\(name)*.", "The first time it runs, your iPhone asks if that’s OK. Tap *Always Allow*."],
            button: "Open automations",
            link: "shortcuts://automations"
        )
    }
}
