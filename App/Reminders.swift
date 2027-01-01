import UserNotifications

/// The two nudges people can switch on.
@MainActor
enum Reminders {
    /// Asks the first time. False when notifications are off for Kit, which only the Settings app can change.
    static func areAllowed() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Every evening, at this many minutes after midnight.
    static func checkBalance(at minutes: Int?) {
        cancel(["balance"])
        guard let minutes else { return }
        add("balance", title: "Did any money come in quietly?", text: "Open the balance in your UPI app, then double-tap the back of your phone.",
            at: DateComponents(hour: minutes / 60, minute: minutes % 60), repeats: true)
    }

    /// Once a day for a week, just before the usual visit.
    static func follow(_ tip: Tip?, from now: Date) {
        let ids = (0..<7).map { "tip\($0)" }
        cancel(ids)
        guard let tip else { return }
        for (day, id) in ids.enumerated() {
            guard let date = Calendar.current.date(byAdding: .day, value: day, to: now) else { continue }
            var time = Calendar.current.dateComponents([.year, .month, .day], from: date)
            (time.hour, time.minute) = (tip.remindAt / 60, tip.remindAt % 60)
            add(id, title: tip.title, text: "That keeps \(rupees(tip.keeps)) for your kit.", at: time, repeats: false)
        }
    }

    private static func add(_ id: String, title: String, text: String, at time: DateComponents, repeats: Bool) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = text
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: repeats)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    private static func cancel(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
}
