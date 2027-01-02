import SwiftUI

@main
struct KitApp: App {
    @Environment(\.scenePhase) private var phase

    init() { ReminderAnswers.shared.start() }

    var body: some Scene {
        WindowGroup {
            RootView().environment(Store.shared)
        }
        .onChange(of: phase) {
            guard phase == .active else { return }
            Store.shared.refresh()
            Reminders.planEvenings(for: Store.shared.ledger)
        }
    }
}
