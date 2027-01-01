import SwiftUI

@main
struct KitApp: App {
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView().environment(Store.shared)
        }
        .onChange(of: phase) {
            if phase == .active { Store.shared.refresh() }
        }
    }
}
