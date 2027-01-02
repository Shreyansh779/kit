import SwiftUI

struct ReminderSwitch: View {
    let title: String
    let note: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.text(17, .bold))
                Text(note).font(.text(16)).foregroundStyle(.quietInk)
            }
        }
        .tint(.plastic)
    }
}
