import SwiftUI

struct GuideSheet: View {
    @Environment(\.openURL) private var openURL
    @State private var guide: Shortcut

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
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(guide.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(index + 1)").font(.text(17, .heavy)).frame(width: 20, alignment: .leading)
                        Text(step)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.top, 18)
            Text("Search finds nothing? It can take a few minutes after you install Kit.")
                .foregroundStyle(.quietInk).padding(.top, 14)
            Button("Open Shortcuts", action: openShortcuts).buttonStyle(.big).padding(.top, 22)
            switch guide {
            case .paid: ScreenshotTest().padding(.top, 6)
            case .received, .forgot: EmptyView()
            }
        }
    }

    private func openShortcuts() {
        if let url = URL(string: "shortcuts://") { openURL(url) }
    }
}
