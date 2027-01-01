/// One month of one kind of spending.
struct Spending: Equatable, Sendable, Identifiable {
    struct Shop: Equatable, Sendable, Identifiable {
        var id: String { name }
        let name: String
        let times: Int
        let total: Int
    }

    var id: Purpose { purpose }
    let purpose: Purpose
    let total: Int
    /// The biggest shops, with the small ones added up at the end.
    let shops: [Shop]

    init(purpose: Purpose, entries: [Entry]) {
        self.purpose = purpose
        total = entries.total
        let all = Dictionary(grouping: entries) { $0.name?.lowercased() ?? "" }
            .map { _, group in
                Shop(name: group.last?.name ?? "No name", times: group.count, total: group.total)
            }
            .sorted { ($0.total, $1.name) > ($1.total, $0.name) }
        let rest = all.dropFirst(4)
        shops = rest.count < 2 ? all : Array(all.prefix(4)) + [
            Shop(name: "Everything else", times: rest.reduce(0) { $0 + $1.times }, total: rest.reduce(0) { $0 + $1.total })
        ]
    }

    /// What one full block stands for: the price of one part when that gives a readable bar, otherwise a round amount.
    static func block(part: Int?, biggest: Int) -> Int {
        if let part, (part...part * 8).contains(biggest) { return part }
        let round = [10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10_000, 20_000, 50_000, 100_000, 200_000, 500_000]
        return 100 * (round.first { $0 * 600 >= biggest } ?? 1_000_000)
    }
}
