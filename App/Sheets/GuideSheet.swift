import SwiftUI

/// Gets one of the shortcuts onto the phone. iOS lets no app add them by itself, so Kit has it signed and hands it to Shortcuts.
struct GuideSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var guide: Shortcut
    /// The ones that are signed. Another tap opens the same file again.
    @State private var files: [Shortcut: URL] = [:]
    @State private var isSigning = false
    /// What went wrong, as a number.
    @State private var trouble: String?
    @State private var isByHand = false

    init(shortcut: Shortcut) {
        _guide = State(initialValue: shortcut)
        #if DEBUG
        _isSigning = State(initialValue: Demo.screen == "failed")
        #endif
    }

    var body: some View {
        PanelSheet {
            HStack(spacing: 8) {
                ForEach(Shortcut.allCases) { item in
                    Button(item.name) { (guide, trouble) = (item, nil) }.buttonStyle(.chip(isOn: item == guide))
                }
            }
            .disabled(isSigning)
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
            if isByHand {
                HandSteps(guide: guide).id(guide).padding(.top, 20)
            } else {
                StepList(steps: ["Tap *Add to Shortcuts* below, then *Shortcuts*.", "Tap *Add Shortcut*."]).padding(.top, 20)
                Button(isSigning ? "Getting it ready…" : "Add to Shortcuts") { isSigning = true }.buttonStyle(.big).disabled(isSigning).padding(.top, 22)
                if let trouble {
                    Text("Kit couldn’t get it signed (error \(trouble)). Check your internet and tap again, or make it by hand.").font(.text(17, .bold)).padding(.top, 14)
                } else {
                    Text(isSigning ? "Getting it signed takes about half a minute. Stay on this page." : "iPhones only take signed shortcuts. A free service, Shortcuty, gets this one signed, and Apple keeps a public copy. It holds Kit’s steps, nothing about your money.")
                        .foregroundStyle(.quietInk).padding(.top, 14)
                }
            }
            Button(isByHand ? "Add it ready-made" : "Make it by hand") { isByHand.toggle() }
                .buttonStyle(.quiet).disabled(isSigning).padding(.top, 6)
            if guide == .paid {
                NextSteps.backTap(isByHand ? "Save payment screen" : guide.name)
            } else if !isByHand {
                NextSteps.switchOn(guide.name)
            }
            if !store.ledger.isReady(guide) { Button("I added it", action: finish).buttonStyle(.quiet).padding(.top, 6) }
            if guide == .paid { ScreenshotTest().padding(.top, 6) }
        }
        .task(id: isSigning) { if isSigning { await add() } }
    }

    private func add() async {
        trouble = nil
        do {
            let file = if let known = files[guide] { known } else { try await ShortcutSigner.file(for: guide) }
            files[guide] = file
            if !OpenMenu.show(for: file) { throw URLError(.cannotOpenFile) }
        } catch {
            trouble = String((error as NSError).code)
        }
        isSigning = false
    }

    private func finish() {
        store.change { $0.made = ($0.made ?? []).union([guide.rawValue]) }
        // These two answer with a notification.
        if guide != .paid { Task { await Reminders.areAllowed() } }
        dismiss()
    }
}
