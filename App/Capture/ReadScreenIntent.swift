import AppIntents
import UniformTypeIdentifiers

/// The step after "Take Screenshot" in the double-tap shortcut.
struct ReadScreenIntent: AppIntent {
    static let title: LocalizedStringResource = "Save payment screen"
    static let description = IntentDescription("Reads a screenshot of a UPI app and saves the payment or the balance on it. The screenshot isn’t kept.")

    @Parameter(title: "Screenshot", supportedContentTypes: [.image], inputConnectionBehavior: .connectToPreviousIntentResult)
    var screenshot: IntentFile

    @Parameter(title: "What was it for?")
    var purpose: Purpose?

    static var parameterSummary: some ParameterSummary {
        Summary("Save the payment on \(\.$screenshot)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = Store.shared
        let lines = try await ScreenReader.lines(in: screenshot.data)
        let receipt = store.take(Screen(lines))
        store.change { $0.usedDoubleTap = true }
        // Saved by now, so nothing is lost when nobody answers.
        if var payment = receipt.unsure {
            payment.purpose = try await $purpose.requestDisambiguation(among: Purpose.allCases, dialog: "\(receipt.message) What was it for?")
            store.change { $0.update(payment) }
        }
        return .result(dialog: "\(receipt.message)")
    }
}
