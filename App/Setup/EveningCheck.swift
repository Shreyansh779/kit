import SwiftUI

/// A daily nudge to check the balance, because some money comes in without any message.
struct EveningCheck: View {
    @Environment(Store.self) private var store
    @State private var isOn = Store.shared.ledger.eveningCheck != nil
    @State private var time = Calendar.current.startOfDay(for: .now).addingTimeInterval(Double(Store.shared.ledger.eveningCheck ?? 21 * 60) * 60)
    @State private var isBlocked = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ReminderSwitch(title: "Check my balance", note: "Open it in a UPI app and double-tap. Finds money that came in without a message.", isOn: $isOn)
            if isOn { DatePicker("At", selection: $time, displayedComponents: .hourAndMinute) }
            if isBlocked { NotificationsOff() }
        }
        .onChange(of: isOn) { update() }
        .onChange(of: time) { update() }
    }

    private func update() {
        Task {
            if isOn, await !Reminders.areAllowed() {
                isBlocked = true
                isOn = false
                return
            }
            if isOn { isBlocked = false }
            let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
            let minutes = isOn ? (parts.hour ?? 21) * 60 + (parts.minute ?? 0) : nil
            Reminders.checkBalance(at: minutes)
            store.change { $0.eveningCheck = minutes }
        }
    }
}
