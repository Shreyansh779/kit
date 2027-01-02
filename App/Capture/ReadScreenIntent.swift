import AppIntents
import UniformTypeIdentifiers

/// The step after "Take Screenshot" in the double-tap shortcut.
struct ReadScreenIntent: AppIntent {
    static let title: LocalizedStringResource = "Save payment screen"
    static let description = IntentDescription("Reads a screenshot of a UPI app and saves the payment or the balance on it. The screenshot isn’t kept.")

    @Parameter(title: "Screenshot", supportedContentTypes: [.image], inputConnectionBehavior: .connectToPreviousIntentResult)
    var screenshot: IntentFile

    @Parameter(title: "Amount")
    var amount: Double?

    @Parameter(title: "What was it for?")
    var purpose: Purpose?

    static var parameterSummary: some ParameterSummary {
        Summary("Save the payment on \(\.$screenshot)") {
            // iOS only asks for what is listed here.
            \.$amount
            \.$purpose
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = Store.shared
        // An error would end the shortcut without a word, so Kit always answers.
        guard let lines = try? await ScreenReader.lines(in: screenshot.data) else {
            return .result(dialog: "I couldn’t read that screen. You can add the payment by hand in Kit.")
        }
        var screen = Screen(lines)
        if screen == .noAmount, let amount = try? await $amount.requestValue("I couldn’t read the amount. How much was it?") {
            guard amount > 0, amount < 1_000_000_000 else { return .result(dialog: "Nothing was saved.") }
            screen = Screen(lines, amount: Int((amount * 100).rounded()))
        }
        let receipt = store.take(screen)
        try store.confirm()
        store.ran(.paid)
        // Saved by now, so nothing is lost when nobody answers.
        if var payment = receipt.unsure,
           let purpose = try? await $purpose.requestDisambiguation(among: Purpose.allCases, dialog: "\(receipt.message) What was it for?") {
            payment.purpose = purpose
            store.change { $0.update(payment) }
        }
        return .result(dialog: "\(receipt.message)")
    }
}
