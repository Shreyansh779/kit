/// The three ways money gets into Kit, and how to set each one up in Shortcuts.
enum Guide: String, CaseIterable, Identifiable {
    case paid = "I paid", received = "Money in", forgot = "I forgot"

    var id: Self { self }

    var title: String {
        switch self {
        case .paid: "Double-tap\nwhen you pay"
        case .received: "Money that\ncomes in"
        case .forgot: "When you forget\nto double-tap"
        }
    }

    var note: String {
        switch self {
        case .paid: "Your phone takes a screenshot of the paid screen and Kit reads it. The screenshot isn’t kept."
        case .received: "Kit reads the message your UPI app shows when someone pays you."
        case .forgot: "When you leave a UPI app, a box asks what you paid. It stays quiet if you already double-tapped."
        }
    }

    var steps: [String] {
        switch self {
        case .paid: [
            "Open Shortcuts. Tap +, then Edit.",
            "Search for “Take Screenshot” and add it.",
            "Search for “Save payment screen” and add it below.",
            "Tap the back arrow. It saves itself as “Save payment screen”.",
            "Open the Settings app. Go to Accessibility, Touch, Back Tap, Double Tap, and pick “Save payment screen”.",
        ]
        case .received: [
            "Open Shortcuts. Tap +, then Edit, then Automation.",
            "Scroll to Notification and tap it. Tap App and pick a UPI app. The + adds another.",
            "Search for “Save money received” and add it.",
            "For Title, pick Shortcut Input, then Title. For Message, pick Shortcut Input, then Body.",
            "Tap the back arrow. It saves itself.",
        ]
        case .forgot: [
            "Open Shortcuts. Tap +, then Edit, then Automation.",
            "Scroll to App and tap it. Tap App again and pick a UPI app. The + adds another.",
            "Tap Opened and pick Closed.",
            "Search for “Ask what I paid” and add it.",
            "Tap the back arrow. It saves itself.",
        ]
        }
    }
}
