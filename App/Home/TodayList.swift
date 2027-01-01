import SwiftUI

struct TodayList: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?

    var body: some View {
        let days = store.ledger.days()
        let questions = store.ledger.questions(now: store.now).prefix(3)
        let today = days.first { Calendar.current.isDate($0.date, inSameDayAs: store.now) }?.entries.filter { entry in !questions.contains { $0.id == entry.id } } ?? []
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Heading(text: "Today", size: 20)
                Spacer()
                if !days.isEmpty {
                    Button("All days") { panel = .history }.buttonStyle(.link)
                }
            }
            ForEach(questions) { QuestionCard(entry: $0, panel: $panel).padding(.vertical, 6) }
            ForEach(today) { EntryRow(entry: $0, panel: $panel).transition(.offset(y: -12).combined(with: .opacity)) }
            if questions.isEmpty, today.isEmpty {
                Text("Nothing yet. Your payments will show up here.").foregroundStyle(.softInk).padding(.vertical, 8)
            }
        }
        .animation(.easeOut(duration: 0.35), value: today)
    }
}
