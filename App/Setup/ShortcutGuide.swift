import Foundation

/// What each shortcut is for, and how to get it. Words between stars are the ones to tap.
extension Shortcut: Identifiable {
    var id: Self { self }

    var name: String {
        switch self {
        case .paid: "I paid"
        case .received: "Money in"
        case .forgot: "I forgot"
        }
    }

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
        case .forgot: "When you leave a UPI app, Kit asks if you just paid. It stays quiet if you already double-tapped."
        }
    }

    /// Adding the ready-made one. Only an automation has something to switch on.
    var steps: [String] {
        switch self {
        case .paid: ["Tap *Add to Shortcuts* below, then *Shortcuts*.", "Tap *Add Shortcut*."]
        case .received, .forgot: ["Tap *Add to Shortcuts* below, then *Shortcuts*.", "Tap *Set Up Shortcut*. Turn on *Automation*.", "Tap *Add Shortcut*."]
        }
    }

    func watches(_ app: UPIApp) -> Bool { self != .forgot || !app.isForMore }

    /// The page in Shortcuts where making one by hand starts.
    var blankPage: String { self == .paid ? "shortcuts://create-shortcut" : "shortcuts://create-automation" }

    func handSteps(for installed: [UPIApp]) -> [String] {
        let apps = installed.filter(watches)
        let pick = switch apps.count {
        case 0: "Pick a UPI app. Tap *+* to add another."
        case 1: "Pick *\(apps[0].name)*."
        default: "Pick *\(apps[0].name)*. Tap *+* and add \(apps.dropFirst().map { "*\($0.name)*" }.formatted(.list(type: .and)))."
        }
        return switch self {
        case .paid: [
            "Tap *Edit* at the top, if it’s there.",
            "Search for *Take Screenshot* and tap it.",
            "Search for *Save payment screen* and tap it.",
            "Tap the *back arrow*. It saves itself.",
        ]
        case .received: [
            "Tap *Edit* if it’s there, then *Automation*, then *Notification*.",
            "Tap *App*. " + pick,
            "Search for *Save money received* and tap it.",
            "Tap *Message*, then *Select Variable*, then the blue *Notification*.",
            "Tap the *back arrow*. It saves itself.",
        ]
        case .forgot: [
            "Tap *Edit* if it’s there, then *Automation*, then *App*.",
            "Tap *App* again. " + pick,
            "Tap *Opened* and change it to *Closed*.",
            "Search for *Ask what I paid* and tap it.",
            "Tap the *back arrow*. It saves itself.",
        ]
        }
    }
}
