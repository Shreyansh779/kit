import SwiftUI

/// A switch for every reminder. Opening it the first time asks iOS for permission and turns them on.
struct RemindersSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var nudges = Store.shared.ledger.nudges ?? Nudges()
    @State private var hasTip = Store.shared.ledger.tipUntil.map { $0 > .now } ?? false
    @State private var isBlocked = false

    var body: some View {
        PanelSheet {
            Heading(text: "Reminders", size: 30)
            if isBlocked { NotificationsOff().padding(.top, 10) }
            VStack(alignment: .leading, spacing: 20) {
                ReminderSwitch(title: "Money left in the evening", note: "Says what is left today. Hold it to put it in your kit.", isOn: $nudges.tellsLeftover)
                if nudges.tellsLeftover { DatePicker("At", selection: $nudges.leftoverTime, displayedComponents: .hourAndMinute).padding(.top, -12) }
                ReminderSwitch(title: "After a UPI app closes", note: "Asks if you just paid. Hold it to type the amount. Stays quiet when you double-tapped.", isOn: $nudges.afterClosing)
                ReminderSwitch(title: "Money came in", note: "Tells you when Kit saved it.", isOn: $nudges.moneyIn)
                if hasTip { ReminderSwitch(title: "This week’s tip", note: "Just before your usual time.", isOn: $hasTip) }
                EveningCheck()
            }
            .padding(.top, 18)
            Button("Done") { dismiss() }.buttonStyle(.big).padding(.top, 24)
        }
        .task {
            isBlocked = await !Reminders.areAllowed()
            save()
        }
        .onChange(of: nudges, save)
        .onChange(of: hasTip) {
            guard !hasTip else { return }
            Reminders.follow(nil, from: .now)
            store.change { $0.tipUntil = nil }
        }
    }

    private func save() { store.change { $0.nudges = nudges } }
}

private extension Nudges {
    var tellsLeftover: Bool {
        get { leftover != nil }
        set { leftover = newValue ? Nudges().leftover : nil }
    }

    var leftoverTime: Date {
        get { Calendar.current.startOfDay(for: .now).addingTimeInterval(Double(leftover ?? 0) * 60) }
        set { leftover = Calendar.current.component(.hour, from: newValue) * 60 + Calendar.current.component(.minute, from: newValue) }
    }
}
