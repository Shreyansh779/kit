import AppIntents

/// Runs when a UPI app shows a notification.
struct MoneyInIntent: AppIntent {
    static let title: LocalizedStringResource = "Save money received"
    static let description = IntentDescription("Reads the notification of a UPI app and saves the money that came in. Anything else is ignored.")

    /// Shortcuts hands over a notification as its title and its text, each on a line of its own.
    @Parameter(title: "Message")
    var message: String

    static var parameterSummary: some ParameterSummary {
        Summary("Save money received from \(\.$message)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        // iOS can hand over nothing in the first minutes after a restart.
        if message.allSatisfy(\.isWhitespace) {
            throw SaveError(message: "Kit got an empty message. If money came in, tap your balance in Kit and type the new one.")
        }
        if let payment = Screen.Payment(notification: message) {
            _ = Store.shared.take(.received(payment))
            try Store.shared.confirm()
        }
        return .result()
    }
}
