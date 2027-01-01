import Foundation

struct Day: Identifiable, Equatable, Sendable {
    var id: Date { date }
    /// Midnight at its start.
    let date: Date
    let entries: [Entry]
}
