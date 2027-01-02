import SwiftUI

/// How to make one of the shortcuts. iOS lets no app make them by itself, so Kit opens the right page and names what to tap.
struct GuideSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var guide: Shortcut
    /// The second time, Shortcuts only comes back to the front.
    @State private var opened: Shortcut?
    private let apps = UPIApp.installed

    init(shortcut: Shortcut) { _guide = State(initialValue: shortcut) }

    var body: some View {
        PanelSheet {
            HStack(spacing: 8) {
                ForEach(Shortcut.allCases) { item in
                    Button(item.name) { guide = item }.buttonStyle(.chip(isOn: item == guide))
                }
            }
            Heading(text: guide.title, size: 30).padding(.top, 22)
            Text(guide.note).foregroundStyle(.quietInk).padding(.top, 8)
            if let run = store.ledger.lastRun(of: guide) {
                Label("It works. Last time: \(run.formatted(.relative(presentation: .named)))", systemImage: "checkmark.circle.fill")
                    .font(.text(16, .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.peach, in: .rect(cornerRadius: 18))
                    .padding(.top, 16)
            }
            StepList(steps: guide.steps(for: apps)).padding(.top, 20)
            Button(opened == guide ? "Back to Shortcuts" : "Open Shortcuts", action: openShortcuts).buttonStyle(.big).padding(.top, 22)
            if guide == .paid { BackTapSteps() }
            if !store.ledger.isReady(guide) { Button("I made it", action: finish).buttonStyle(.quiet).padding(.top, 6) }
            if guide == .paid { ScreenshotTest().padding(.top, 6) }
            Text("Search finds nothing? It can take a few minutes after you install Kit.")
                .foregroundStyle(.quietInk).padding(.top, 14)
        }
    }

    private func openShortcuts() {
        guard let url = URL(string: opened == guide ? "shortcuts://" : guide.page) else { return }
        opened = guide
        openURL(url)
    }

    private func finish() {
        store.change { $0.made = ($0.made ?? []).union([guide.rawValue]) }
        // These two answer with a notification.
        if guide != .paid { Task { await Reminders.areAllowed() } }
        dismiss()
    }
}
