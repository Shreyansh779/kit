import UserNotifications

/// Everything Kit says while it isn't open.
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
            add(id, title: tip.title, text: "That keeps \(rupees(tip.keeps)) for your kit.", at: time)
        }
    }

    /// Writes the coming evenings again, because their amounts change with every payment.
    static func planEvenings(for ledger: Ledger) {
        let ids = (0..<7).map { "evening\($0)" }
        cancel(ids)
        let goal = ledger.goalToFill
        for (id, left) in zip(ids, ledger.leftovers()) {
            let streak = ledger.streak(before: left.evening)
            let text = goal.map { goal in
                let question = left.fits < left.amount ? "Put \(rupees(left.fits)) in your \(goal.name) kit and it’s done?" : "Put it in your \(goal.name) kit?"
                return streak > 0 ? "\(question) That makes \(streak + 1) days in a row." : question
            }
            add(id, title: "\(rupees(left.amount)) left today", text: text ?? "Start a kit with it?",
                at: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: left.evening),
                buttons: goal == nil ? nil : .leftover, info: ["amount": left.amount, "goal": goal?.id.uuidString ?? ""])
        }
    }

    /// Asks after a UPI app closes. False when notifications are off, so something else has to ask.
    static func askAboutPayment() async -> Bool {
        guard await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .authorized else { return false }
        add("payment", title: "Did you just pay?", text: "Tap to add it. Or hold this and type the amount.", buttons: .payment)
        return true
    }

    static func askTomorrow(_ title: String, _ text: String) {
        add("tempted \(title)", title: title, text: text, at: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: .now.addingTimeInterval(86_400)))
    }

    static func tell(_ text: String, title: String = "", about id: String) {
        add(id, title: title, text: text)
    }

    private static func add(_ id: String, title: String, text: String, at time: DateComponents? = nil, repeats: Bool = false, buttons: ReminderButtons? = nil, info: [String: Any] = [:]) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = text
        content.sound = .default
        if let buttons { content.categoryIdentifier = buttons.rawValue }
        content.userInfo = info
        let trigger = time.map { UNCalendarNotificationTrigger(dateMatching: $0, repeats: repeats) }
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    private static func cancel(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
}
