import SwiftUI

/// The three screens, the bar that switches between them, and whatever slides up over them.
struct MainView: View {
    @State private var page = Page.home
    @State private var panel: Panel?

    var body: some View {
        ZStack {
            switch page {
            case .home: HomeView(panel: $panel)
            case .spending: SpendingView()
            case .kits: KitsView(panel: $panel)
            }
        }
        .overlay {
            VStack {
                Spacer()
                BottomBar(page: $page).padding(.horizontal, 24).padding(.bottom, 22)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .sheet(item: $panel) { panel in
            switch panel {
            case .entry(let entry, let isNew): EntrySheet(entry: entry, isNew: isNew)
            case .goal(nil): NewKitSheet()
            case .goal(let goal?): KitSheet(goal: goal)
            case .balance: BalanceSheet()
            case .history: HistorySheet(panel: $panel)
            case .guide: GuideSheet()
            case .settings: SettingsSheet(panel: $panel)
            }
        }
        #if DEBUG
        .task { openForPicture() }
        #endif
    }

    #if DEBUG
    private func openForPicture() {
        switch Demo.screen {
        case "spending": page = .spending
        case "kits": page = .kits
        case "pay": panel = .entry(Entry(kind: .paid, amount: 80_00, date: Demo.now, name: "Corner Juice"), isNew: true)
        case "add": panel = .goal(nil)
        case "goal": panel = .goal(Store.shared.ledger.currentGoal)
        case "balance": panel = .balance
        case "history": panel = .history
        case "guide": panel = .guide
        case "settings": panel = .settings
        default: break
        }
    }
    #endif
}
