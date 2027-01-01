import SwiftUI

struct HistorySheet: View {
    @Environment(Store.self) private var store
    @Binding var panel: Panel?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                Heading(text: "All days", size: 30)
                ForEach(store.ledger.days()) { day in
                    Heading(text: title(day.date), size: 20).padding(.top, 26).padding(.bottom, 4)
                    ForEach(day.entries) { EntryRow(entry: $0, panel: $panel) }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
        }
        .font(.text(17))
        .foregroundStyle(.ink)
        .monospacedDigit()
        .presentationCornerRadius(34)
        .presentationBackground(.white)
        .presentationDragIndicator(.visible)
    }

    private func title(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: store.now) { return "Today" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: store.now), calendar.isDate(date, inSameDayAs: yesterday) { return "Yesterday" }
        return date.formatted(.dateTime.weekday(.wide).day().month())
    }
}
