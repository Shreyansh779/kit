import SwiftUI

/// The three screens, the bar that switches between them, and whatever slides up over them.
struct MainView: View {
    @State private var page = Page.home
    @State private var panel: Panel?
    private let answers = ReminderAnswers.shared
    @Environment(\.scenePhase) private var phase
    private let isFixed = UserDefaults.standard.bool(forKey: "fixed")

    var body: some View {
        ZStack {
            switch page {
            case .home: HomeView(panel: $panel)
            case .spending: SpendingView(panel: $panel)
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
            case .guide(let shortcut): GuideSheet(shortcut: shortcut)
            case .reminders: RemindersSheet()
            case .settings: SettingsSheet(panel: $panel)
            case .tempted: TemptedSheet()
            }
        }
        .onChange(of: answers.panel?.id, initial: true) {
            guard !isFixed, let wanted = answers.panel else { return }
            (panel, answers.panel) = (wanted, nil)
        }
        .onChange(of: phase == .active ? answers.panel?.id : nil, initial: true) {
            guard isFixed, phase == .active, let wanted = answers.panel else { return }
            (panel, answers.panel) = (wanted, nil)
        }
        .task {
            // Like the gear being tapped later on, to see if a lost page blocks the next one.
            try? await Task.sleep(for: .seconds(16))
            panel = .settings
        }
        #if DEBUG
        .task { await openForPicture() }
        #endif
    }

    #if DEBUG
    private func openForPicture() async {
        switch Demo.screen {
        case "spending": page = .spending
        case "kits": page = .kits
        case "pay": panel = .entry(Entry(kind: .paid, amount: 80_00, date: Demo.now, name: "Corner Juice"), isNew: true)
        case "add": panel = .goal(nil)
        case "goal": panel = .goal(Store.shared.ledger.currentGoal)
        case "balance": panel = .balance
        case "history": panel = .history
        case "guide": panel = .guide(.paid)
        case "received": panel = .guide(.received)
        case "forgot", "failed": panel = .guide(.forgot)
        case "reminders": panel = .reminders
        case "tempted": panel = .tempted
        case "settings": panel = .settings
        case "snap":
            try? await Task.sleep(for: .seconds(2))
            guard let goal = Store.shared.ledger.currentGoal else { return }
            Store.shared.save(Store.shared.ledger.progress(goal).need, for: goal)
        default: break
        }
    }
    #endif
}
