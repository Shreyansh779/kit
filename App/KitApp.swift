import SwiftUI

@main
struct KitApp: App {
    @Environment(\.scenePhase) private var phase

    init() {
        ReminderAnswers.shared.start()
        #if DEBUG
        // Like a tapped notification that starts the app.
        if UserDefaults.standard.bool(forKey: "tapped") { ReminderAnswers.shared.panel = .balance }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView().environment(Store.shared)
        }
        .onChange(of: phase) {
            guard phase == .active else { return }
            Store.shared.refresh()
            Store.shared.change { $0.lookForKits(outOf: KitShelf.shared.kits.count, pick: KitShelf.shared.picker.pick) }
            Reminders.planEvenings(for: Store.shared.ledger)
        }
    }
}
