import PhotosUI
import SwiftUI

/// Reads a screenshot the person picks and says what it found. Saves nothing.
struct ScreenshotTest: View {
    @State private var picked: PhotosPickerItem?
    @State private var answer: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PhotosPicker("Test it with a screenshot", selection: $picked, matching: .screenshots).buttonStyle(.quiet)
            if let answer {
                Text(answer)
                    .font(.text(16, .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.peach, in: .rect(cornerRadius: 18))
            }
        }
        .task(id: picked) { await test() }
    }

    private func test() async {
        guard let picked else { return }
        answer = "Reading it…"
        do {
            guard let data = try await picked.loadTransferable(type: Data.self) else { throw CocoaError(.fileReadUnknown) }
            let lines = try await ScreenReader.lines(in: data)
            answer = words(for: Screen(lines))
        } catch {
            answer = "I couldn’t open that picture. Try another one."
        }
        self.picked = nil
    }

    private func words(for screen: Screen?) -> String {
        switch screen {
        case .paid(let payment): "It works. I read \(rupees(payment.amount))\(payment.name.map { " to \($0)" } ?? "")."
        case .received(let payment): "It works. I read \(rupees(payment.amount)) coming in\(payment.name.map { " from \($0)" } ?? "")."
        case .balance(let amount): "It works. I read a balance of \(rupees(amount))."
        case .notDone: "That payment didn’t go through, so I wouldn’t save it."
        case .noAmount: "I know this screen, but I can’t read the amount. I would ask you for it."
        case nil: "I couldn’t find a payment there. Try the screen that says it’s paid."
        }
    }
}
