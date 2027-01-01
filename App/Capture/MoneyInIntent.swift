import AppIntents

/// Runs when a UPI app shows a notification.
struct MoneyInIntent: AppIntent {
    static let title: LocalizedStringResource = "Save money received"
    static let description = IntentDescription("Reads the notification of a UPI app and saves the money that came in. Anything else is ignored.")

    @Parameter(title: "Title")
    var heading: String?

    @Parameter(title: "Message")
    var message: String?

    static var parameterSummary: some ParameterSummary {
        Summary("Save money received. Title \(\.$heading), message \(\.$message)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        let text = [heading, message].compactMap(\.self).joined(separator: "\n")
        if let payment = Screen.Payment(notification: text) {
            _ = Store.shared.take(.received(payment))
            try Store.shared.confirm()
        }
        return .result()
    }
}
