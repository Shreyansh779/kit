import UserNotifications

/// The answers under a reminder.
enum ReminderButtons: String, CaseIterable {
    case leftover, payment

    /// The one that does something. The other just puts the reminder away.
    static let yes = "yes"

    var category: UNNotificationCategory {
        let actions: [UNNotificationAction] = switch self {
        case .leftover:
            [UNNotificationAction(identifier: Self.yes, title: "Put it in"), UNNotificationAction(identifier: "no", title: "Not today")]
        case .payment:
            [UNTextInputNotificationAction(identifier: Self.yes, title: "Yes, type it", textInputButtonTitle: "Save", textInputPlaceholder: "80 chai"),
             UNNotificationAction(identifier: "no", title: "No")]
        }
        return UNNotificationCategory(identifier: rawValue, actions: actions, intentIdentifiers: [])
    }
}
