import Foundation

/// Finds the kit that fits what someone typed, with a word list and some patience for typos.
struct KitPicker: Sendable {
    struct Words: Decodable, Sendable {
        let kit: String
        let words: [String]
        /// How sure each word makes us. An object beats a place, and a place beats a vague word.
        let scores: [Int]
    }

    private let list: [Words]
    private let known: Set<String>
    /// Ordinary words that look like a typo of something else.
    private let ignored: Set<String> = [
        "insta", "project", "place", "money", "month", "after", "first", "friend", "friends", "sister", "brother", "something",
        "saving", "savings", "paise", "karna", "chahiye", "apna", "mera", "naya", "white", "black",
    ]

    init(_ list: [Words]) {
        self.list = list
        known = Set(list.flatMap(\.words))
    }

    func pick(_ goal: String) -> String? {
        let clean = goal.lowercased().filter { $0 != "'" && $0 != "’" }
            .split { !$0.isASCII || !$0.isLetter && !$0.isNumber }.map(String.init)
        let text = " " + clean.joined(separator: " ") + " "
        let loose = clean.filter { $0.count > 4 && !known.contains($0) && !known.contains(singular($0)) && !ignored.contains($0) }

        var best = (score: 0, kit: String?.none)
        for entry in list {
            for (word, score) in zip(entry.words, entry.scores) {
                let found = match(word, in: text, loose: loose).map { $0 + score } ?? 0
                if found > best.score { best = (found, entry.kit) }
            }
        }
        return best.kit
    }

    /// Longer words count for a little more, and a near miss for a little less. Nil when it isn't there.
    private func match(_ word: String, in text: String, loose: [String]) -> Int? {
        if text.contains(" \(word) ") || text.contains(" \(word)s ") { return word.count }
        guard word.count > 4, !word.contains(" ") else { return nil }
        return loose.compactMap { typed in
            if typed.first == word.first, min(edits(typed, word), edits(singular(typed), word)) <= (word.count > 7 ? 2 : 1) { return word.count - 3 }
            return word.count > 5 && typed.contains(word) ? word.count - 4 : nil
        }.max()
    }

    private func singular(_ word: String) -> String { word.hasSuffix("s") ? String(word.dropLast()) : word }

    /// How many letters to add, drop, change or swap to get from one word to the other.
    private func edits(_ first: String, _ second: String) -> Int {
        let a = Array(first.utf8), b = Array(second.utf8)
        var table = (0...a.count).map { row in (0...b.count).map { row == 0 ? $0 : $0 == 0 ? row : 0 } }
        for i in a.indices {
            for j in b.indices {
                table[i + 1][j + 1] = min(table[i][j + 1] + 1, table[i + 1][j] + 1, table[i][j] + (a[i] == b[j] ? 0 : 1))
                if i > 0, j > 0, a[i] == b[j - 1], a[i - 1] == b[j] { table[i + 1][j + 1] = min(table[i + 1][j + 1], table[i - 1][j - 1] + 1) }
            }
        }
        return table[a.count][b.count]
    }
}
