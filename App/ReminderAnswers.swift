import UserNotifications

/// Does what someone answers on a reminder, and opens the right thing when they tap one.
@MainActor @Observable
final class ReminderAnswers: NSObject {
    static let shared = ReminderAnswers()

    /// What a tapped reminder wants to show.
    var panel: Panel?

    /// Has to run before the app has finished starting, or the first answer gets lost.
    func start() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.setNotificationCategories(Set(ReminderButtons.allCases.map(\.category)))
    }

    private func take(_ answer: Answer) {
        let store = Store.shared
        switch (answer.id, answer.action) {
        case ("payment", ReminderButtons.yes):
            let known = store.ledger.entries
            let receipt = store.change { $0.take(answer: answer.text, at: answer.date) }
            // Tapping "payment" adds one by hand, so that is only for an answer that wasn't saved.
            Reminders.tell(store.trouble ?? receipt.message, about: store.ledger.entries == known ? "payment" : "paid")
        case ("payment", UNNotificationDefaultActionIdentifier):
            panel = .entry(Entry(kind: .paid, amount: 0, date: answer.date), isNew: true)
        case ("money", UNNotificationDefaultActionIdentifier):
            panel = store.ledger.goalToFill.map { .goal($0) }
        case ("balance", UNNotificationDefaultActionIdentifier):
            panel = .balance
        case (_, ReminderButtons.yes):
            putIn(answer)
        case (_, UNNotificationDefaultActionIdentifier) where answer.id.hasPrefix("evening") && store.ledger.goalToFill == nil:
            panel = .goal(nil)
        default: break
        }
    }

    private func putIn(_ answer: Answer) {
        let store = Store.shared
        guard let goal = store.ledger.goals.first(where: { $0.id == answer.goal }), store.ledger.needsMoney(goal) else {
            return Reminders.tell(store.trouble ?? "That kit doesn’t need money any more, so nothing was moved.", about: "evening")
        }
        let before = store.ledger.progress(goal).parts
        let saved = store.change { $0.saveLeftover(answer.amount, from: answer.date, into: goal) }
        let progress = store.ledger.progress(goal), parts = KitShelf.shared.art(goal.kit).kit.parts
        if let trouble = store.trouble {
            Reminders.tell(trouble, about: "evening")
        } else if let saved {
            let click = progress.parts > before ? "Click! That’s the \(parts[progress.parts - 1].name) done. " : ""
            Reminders.tell("\(click)\(rupees(saved)) is in your \(goal.name) kit. \(progress.isDone ? "All ten parts are on. Go and get it!" : "\(progress.parts) of 10 parts.")", about: "evening")
        } else {
            Reminders.tell("Nothing is left of that day’s money any more.", about: "evening")
        }
    }
}

extension ReminderAnswers: UNUserNotificationCenterDelegate {
    /// Shows reminders while Kit is open too.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let request = response.notification.request, info = request.content.userInfo
        let answer = Answer(id: request.identifier, action: response.actionIdentifier, date: response.notification.date,
                            text: (response as? UNTextInputNotificationResponse)?.userText ?? "", amount: info["amount"] as? Int ?? 0, goal: (info["goal"] as? String).flatMap(UUID.init(uuidString:)))
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in
            ReminderAnswers.shared.take(answer)
            done()
        }
    }
}

private struct Answer: Sendable {
    let id: String
    let action: String
    let date: Date
    let text: String
    let amount: Int
    let goal: UUID?
}
