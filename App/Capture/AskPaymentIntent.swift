import AppIntents

/// The backup for a forgotten double-tap. Runs when a UPI app closes.
struct AskPaymentIntent: AppIntent {
    static let title: LocalizedStringResource = "Ask what I paid"
    static let description = IntentDescription("Asks for the amount when you leave a UPI app. Stays quiet when the payment is already saved.")

    @Parameter(title: "Amount")
    var amount: Double?

    @Parameter(title: "What was it for?")
    var purpose: Purpose?

    static var parameterSummary: some ParameterSummary {
        Summary("Ask what I paid") {
            // iOS only asks for what is listed here.
            \.$amount
            \.$purpose
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        let store = Store.shared
        store.ran(.forgot)
        guard store.ledger.nudges?.afterClosing ?? true, !store.ledger.paidJustNow() else { return .result() }
        if await Reminders.askAboutPayment() { return .result() }
        // Notifications are off for Kit, so a box asks.
        let amount = try await $amount.requestValue("How much did you pay?")
        // Zero means nothing was paid.
        guard amount > 0, amount < 1_000_000_000 else { return .result() }
        let entry = Entry(kind: .paid, amount: Int((amount * 100).rounded()), date: .now)
        guard var payment = store.change({ $0.add(entry) }) else { return .result() }
        try store.confirm()
        payment.purpose = try await $purpose.requestDisambiguation(among: Purpose.allCases, dialog: "What was it for?")
        store.change { $0.update(payment) }
        try store.confirm()
        return .result()
    }
}
